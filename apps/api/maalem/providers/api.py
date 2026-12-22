"""Public catalogue of professionals: search, profiles, reviews and free slots."""

from datetime import date, timedelta
from typing import Any

from django.db.models import (
    Case,
    ExpressionWrapper,
    F,
    FloatField,
    Min,
    Prefetch,
    Q,
    QuerySet,
    Value,
    When,
)
from django.db.models.functions import Cast
from django.http import HttpRequest
from django.utils import timezone
from ninja import Field, Query, Router, Schema
from ninja.pagination import PageNumberPagination, paginate

from maalem.core.errors import ApiError, NotFound
from maalem.reviews.models import Review

from .availability import available_slots, provider_timezone
from .models import PricingUnit, ProviderProfile, ProviderService, ProviderStatus
from .schemas import ProviderCardOut, ProviderDetailOut, ProviderFilters, ReviewPublicOut, SlotDayOut

router = Router(tags=["professionals"])

# Bayesian average: a new professional with few reviews ranks near the prior.
PRIOR_RATING = 4.0
PRIOR_WEIGHT = 3


def public_providers() -> QuerySet[ProviderProfile]:
    """Approved professionals whose account is active."""
    return ProviderProfile.objects.filter(
        status=ProviderStatus.APPROVED, user__is_active=True
    ).select_related("city")


def search_providers(filters: ProviderFilters) -> QuerySet[ProviderProfile]:
    """Approved professionals matching the search filters (text, city, category, district, rating,
    price, weekday, consultations, verified), sorted as asked.
    """
    qs = public_providers()
    service_filter = Q(services__is_active=True)
    if filters.city:
        qs = qs.filter(city__slug=filters.city)
    if filters.category:
        qs = qs.filter(categories__slug=filters.category)
        service_filter &= Q(services__category__slug=filters.category)
    if filters.district:
        qs = qs.filter(Q(districts__slug=filters.district) | Q(districts__isnull=True))
    if filters.min_rating is not None:
        qs = qs.filter(rating_avg__gte=filters.min_rating)
    if filters.consultations:
        qs = qs.filter(accepts_consultations=True)
    if filters.verified:
        qs = qs.filter(is_verified=True)
    if filters.available_on:
        qs = qs.filter(availability_rules__weekday=filters.available_on.weekday())
    if filters.q:
        term = filters.q.strip()
        qs = qs.filter(
            Q(display_name__icontains=term)
            | Q(headline__icontains=term)
            | Q(services__title__icontains=term, services__is_active=True)
            | Q(categories__name_fr__icontains=term)
            | Q(categories__name_ar__icontains=term)
            | Q(categories__name_en__icontains=term)
            | Q(categories__name_es__icontains=term)
        )

    ids = qs.values("pk")
    qs = (
        public_providers()
        .filter(pk__in=ids)
        .annotate(
            starting_price=Min("services__price_amount", filter=service_filter),
            score=ExpressionWrapper(
                (Cast("rating_avg", FloatField()) * F("rating_count") + PRIOR_RATING * PRIOR_WEIGHT)
                / (F("rating_count") + PRIOR_WEIGHT),
                output_field=FloatField(),
            ),
        )
        .prefetch_related("categories")
    )
    if filters.max_price is not None:
        qs = qs.filter(starting_price__lte=filters.max_price)

    orderings: dict[str, list[Any]] = {
        "recommended": ["-is_verified", "-score", "-completed_jobs", "pk"],
        "rating": ["-rating_avg", "-rating_count", "pk"],
        "reviews": ["-rating_count", "-rating_avg", "pk"],
        "newest": ["-approved_at", "pk"],
        "price": [
            Case(When(starting_price__isnull=True, then=Value(1)), default=Value(0)),
            "starting_price",
            "pk",
        ],
    }
    return qs.order_by(*orderings[filters.sort])


def get_public_provider(slug: str) -> ProviderProfile:
    """An approved professional by slug, with their categories, districts, services and portfolio.
    Raises NotFound otherwise.
    """
    provider = (
        public_providers()
        .prefetch_related(
            "categories",
            "districts",
            "portfolio__category",
            "availability_rules",
            Prefetch("services", queryset=ProviderService.objects.select_related("category")),
        )
        .filter(slug=slug)
        .first()
    )
    if provider is None:
        raise NotFound("Unknown professional.")
    return provider


@router.get("", response=list[ProviderCardOut], summary="Search professionals")
@paginate(PageNumberPagination, page_size=20)
def list_providers(request: HttpRequest, filters: Query[ProviderFilters]):
    """Search approved professionals by text, city, category, district, rating, price, working day,
    consultations or verified identity. Paginated.
    """
    return search_providers(filters)


@router.get("/{slug}", response=ProviderDetailOut, summary="Professional profile")
def provider_detail(request: HttpRequest, slug: str):
    """Public profile of an approved professional: services, prices, districts, portfolio and
    rating.
    """
    return get_public_provider(slug)


@router.get("/{slug}/reviews", response=list[ReviewPublicOut], summary="Published reviews")
@paginate(PageNumberPagination, page_size=20)
def provider_reviews(request: HttpRequest, slug: str):
    """Published reviews of a professional, newest first. Paginated."""
    provider = get_public_provider(slug)
    return Review.objects.filter(provider=provider, is_published=True).select_related("customer", "booking")


class AvailabilityQuery(Schema):
    start: date | None = None
    days: int = Field(7, ge=1, le=31)
    kind: str = Field("service", pattern="^(service|consultation)$")
    service_id: int | None = None
    quantity: int = Field(1, ge=1, le=12)


@router.get("/{slug}/availability", response=list[SlotDayOut], summary="Free time slots")
def provider_availability(request: HttpRequest, slug: str, query: Query[AvailabilityQuery]):
    """Free start times of a professional, day by day, for a given service or for a consultation."""
    provider = get_public_provider(slug)
    if query.kind == "consultation":
        duration = provider.consultation_duration_minutes
    else:
        service = next((s for s in provider.services.all() if s.pk == query.service_id), None)
        if service is None or not service.is_active:
            raise ApiError("service_unavailable", "Choose one of the professional's services.")
        duration = (
            60 * query.quantity
            if service.pricing_unit == PricingUnit.HOURLY
            else service.estimated_duration_minutes
        )
    start = query.start or timezone.now().astimezone(provider_timezone(provider)).date()
    if start > timezone.now().date() + timedelta(days=90):
        raise ApiError("too_far", "Choose a date within the next 90 days.")
    return [
        {"date": day, "slots": slots} for day, slots in available_slots(provider, start, query.days, duration)
    ]
