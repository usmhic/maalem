"""Professional dashboard: the caller manages their own profile and business."""

from django.conf import settings
from django.db import transaction
from django.db.models import Count, Q
from django.http import HttpRequest
from django.utils import timezone
from ninja import File, Form, Router, Schema, Status
from ninja.files import UploadedFile

from maalem.catalog.models import ServiceCategory
from maalem.core.auth import current_user, jwt_auth, require_provider
from maalem.core.errors import ApiError, NotFound
from maalem.core.media import sanitize_image
from maalem.core.schemas import OkOut
from maalem.geo.models import City, District

from .models import PortfolioImage, ProviderProfile, ProviderService, TimeOff
from .schemas import (
    AvailabilityIn,
    AvailabilityRuleSchema,
    PortfolioOut,
    ProviderPrivateOut,
    ProviderProfileIn,
    ProviderProfileUpdateIn,
    ServiceIn,
    ServiceOut,
    ServiceUpdateIn,
    TimeOffIn,
    TimeOffOut,
)
from .services import replace_availability, resubmit_profile, unique_slug, validate_rib

router = Router(tags=["professional dashboard"], auth=jwt_auth)

MAX_PORTFOLIO_IMAGES = 30


def _profile(request: HttpRequest) -> ProviderProfile:
    profile = require_provider(request)
    return (
        ProviderProfile.objects.select_related("city", "user")
        .prefetch_related(
            "categories", "districts", "portfolio__category", "availability_rules", "services__category"
        )
        .get(pk=profile.pk)
    )


def _categories(slugs: list[str]) -> list[ServiceCategory]:
    found = list(ServiceCategory.objects.filter(slug__in=slugs, is_active=True))
    if len(found) != len(set(slugs)):
        raise ApiError("unknown_category", "One of the categories does not exist.")
    return found


def _districts(city: City, slugs: list[str]) -> list[District]:
    found = list(city.districts.filter(slug__in=slugs, is_active=True))
    if len(found) != len(set(slugs)):
        raise ApiError("unknown_district", "One of the districts does not exist in this city.")
    return found


def _check_consultation_price(price: int, categories: list[ServiceCategory]) -> None:
    ceiling = min((c.consultation_price_max for c in categories), default=0)
    if price > ceiling:
        raise ApiError(
            "consultation_price_too_high",
            f"Consultations in these categories cost at most {ceiling // 100} MAD.",
        )


@router.post("/profile", response={201: ProviderPrivateOut}, summary="Become a professional")
def create_profile(request: HttpRequest, payload: ProviderProfileIn):
    """Create a professional profile for the signed-in user. It is reviewed by staff before
    customers can find it.
    """
    user = current_user(request)
    if user.provider_or_none is not None:
        raise ApiError("profile_exists", "You already have a professional profile.", status=409)
    slug = payload.city or (user.city.slug if user.city else settings.DEFAULT_CITY_SLUG)
    city = City.objects.filter(slug=slug, is_active=True).first()
    if city is None:
        raise ApiError("unknown_city", "This city is not available.")
    categories = _categories(payload.categories)
    districts = _districts(city, payload.districts)
    _check_consultation_price(payload.consultation_price, categories)
    with transaction.atomic():
        profile = ProviderProfile.objects.create(
            user=user,
            slug=unique_slug(payload.display_name),
            display_name=payload.display_name,
            headline=payload.headline,
            bio=payload.bio,
            city=city,
            years_experience=payload.years_experience,
            languages=list(dict.fromkeys(payload.languages)),
            accepts_consultations=payload.accepts_consultations,
            consultation_price=payload.consultation_price,
            consultation_mode=payload.consultation_mode,
            consultation_duration_minutes=payload.consultation_duration_minutes,
        )
        profile.categories.set(categories)
        profile.districts.set(districts)
    request.user = user
    return Status(201, _profile(request))


@router.get("/profile", response=ProviderPrivateOut, summary="My professional profile")
def get_profile(request: HttpRequest):
    """The signed-in professional's own profile, including private fields such as the payout
    account.
    """
    return _profile(request)


@router.patch("/profile", response=ProviderPrivateOut, summary="Update my professional profile")
def update_profile(request: HttpRequest, payload: ProviderProfileUpdateIn):
    """Update the signed-in professional's profile. Only the fields sent change."""
    profile = _profile(request)
    data = payload.dict(exclude_unset=True)
    categories = _categories(data.pop("categories")) if data.get("categories") else None
    # An empty list clears the districts (the whole city); null leaves them as they are.
    districts = _districts(profile.city, data["districts"]) if data.get("districts") is not None else None
    data.pop("districts", None)
    data.pop("categories", None)
    if data.get("payout_rib"):
        data["payout_rib"] = validate_rib(data["payout_rib"])
    if "languages" in data and data["languages"] is not None:
        data["languages"] = list(dict.fromkeys(data["languages"]))
    effective_categories = categories or list(profile.categories.all())
    price = data.get("consultation_price")
    if price is None:
        price = profile.consultation_price
    _check_consultation_price(price, effective_categories)
    with transaction.atomic():
        for field, value in data.items():
            if value is not None:
                setattr(profile, field, value)
        profile.save()
        if categories is not None:
            profile.categories.set(categories)
        if districts is not None:
            profile.districts.set(districts)
    return _profile(request)


@router.post("/profile/submit", response=ProviderPrivateOut, summary="Send a rejected profile again")
def submit_profile(request: HttpRequest):
    """Send a rejected profile back for review, once it is corrected."""
    resubmit_profile(require_provider(request))
    return _profile(request)


@router.post("/profile/avatar", response=ProviderPrivateOut, summary="Upload a profile picture")
def upload_avatar(request: HttpRequest, image: File[UploadedFile]):
    """Upload or replace the profile picture. Pictures are re-encoded and limited to 5 MB."""
    profile = require_provider(request)
    content = sanitize_image(image)
    if profile.avatar:
        profile.avatar.delete(save=False)
    profile.avatar.save(str(content.name), content, save=True)
    return _profile(request)


# --- Services -------------------------------------------------------------------------


@router.get("/services", response=list[ServiceOut], summary="My services")
def list_services(request: HttpRequest):
    """Services the signed-in professional offers, active or not."""
    return require_provider(request).services.select_related("category")


@router.post("/services", response={201: ServiceOut}, summary="Add a service")
def create_service(request: HttpRequest, payload: ServiceIn):
    """Add a service in one of the profile's categories."""
    profile = require_provider(request)
    category = profile.categories.filter(slug=payload.category).first()
    if category is None:
        raise ApiError("category_not_in_profile", "Add this category to your profile first.")
    if profile.services.count() >= 50:
        raise ApiError("too_many_services", "You can list at most 50 services.")
    service = ProviderService.objects.create(
        provider=profile,
        category=category,
        title=payload.title,
        description=payload.description,
        pricing_unit=payload.pricing_unit,
        price_amount=payload.price_amount,
        estimated_duration_minutes=payload.estimated_duration_minutes,
        is_active=payload.is_active,
        sort_order=profile.services.count(),
    )
    return Status(201, service)


def _own_service(request: HttpRequest, service_id: int) -> ProviderService:
    service = require_provider(request).services.select_related("category").filter(pk=service_id).first()
    if service is None:
        raise NotFound("Unknown service.")
    return service


@router.patch("/services/{service_id}", response=ServiceOut, summary="Edit a service")
def update_service(request: HttpRequest, service_id: int, payload: ServiceUpdateIn):
    """Edit a service. Only the fields sent change. Existing bookings keep the price they were made
    at.
    """
    service = _own_service(request, service_id)
    for field, value in payload.dict(exclude_unset=True).items():
        # Only the price can be cleared; null leaves the other fields as they are.
        if value is not None or field == "price_amount":
            setattr(service, field, value)
    if service.pricing_unit == "on_quote":
        service.price_amount = None
    elif not service.price_amount:
        raise ApiError("price_required", "Set a price unless the service is priced on quote.")
    service.save()
    return service


@router.delete("/services/{service_id}", response=OkOut, summary="Remove a service")
def delete_service(request: HttpRequest, service_id: int):
    """Remove a service. Existing bookings keep a copy of it."""
    service = _own_service(request, service_id)
    # Bookings keep a snapshot of the service, so deleting is safe; the FK is nulled.
    service.delete()
    return {"ok": True}


# --- Availability ---------------------------------------------------------------------


@router.get("/availability", response=list[AvailabilityRuleSchema], summary="My weekly hours")
def get_availability(request: HttpRequest):
    """Weekly working hours of the signed-in professional."""
    return require_provider(request).availability_rules.all()


@router.put("/availability", response=list[AvailabilityRuleSchema], summary="Replace my weekly hours")
def put_availability(request: HttpRequest, payload: AvailabilityIn):
    """Replace the weekly working hours. Periods of a day must not overlap."""
    profile = require_provider(request)
    replace_availability(profile, [(r.weekday, r.start_time, r.end_time) for r in payload.rules])
    return profile.availability_rules.all()


@router.get("/time-off", response=list[TimeOffOut], summary="My upcoming time off")
def list_time_off(request: HttpRequest):
    """Upcoming periods the signed-in professional blocked."""
    return require_provider(request).time_off.filter(ends_at__gt=timezone.now())


@router.post("/time-off", response={201: TimeOffOut}, summary="Block a period")
def create_time_off(request: HttpRequest, payload: TimeOffIn):
    """Block a period so it cannot be booked."""
    profile = require_provider(request)
    if timezone.is_naive(payload.starts_at) or timezone.is_naive(payload.ends_at):
        raise ApiError("timezone_required", "Dates must include a timezone offset.")
    time_off = TimeOff.objects.create(
        provider=profile, starts_at=payload.starts_at, ends_at=payload.ends_at, reason=payload.reason
    )
    return Status(201, time_off)


@router.delete("/time-off/{time_off_id}", response=OkOut, summary="Remove a blocked period")
def delete_time_off(request: HttpRequest, time_off_id: int):
    """Remove a blocked period."""
    deleted, _ = require_provider(request).time_off.filter(pk=time_off_id).delete()
    if not deleted:
        raise NotFound()
    return {"ok": True}


# --- Portfolio ------------------------------------------------------------------------


@router.post("/portfolio", response={201: PortfolioOut}, summary="Add a picture of past work")
def add_portfolio_image(
    request: HttpRequest,
    image: File[UploadedFile],
    caption: Form[str] = "",
    category: Form[str] = "",
):
    """Add a picture of past work, optionally with a caption and category."""
    profile = require_provider(request)
    if profile.portfolio.count() >= MAX_PORTFOLIO_IMAGES:
        raise ApiError("portfolio_full", f"You can upload at most {MAX_PORTFOLIO_IMAGES} pictures.")
    category_obj = profile.categories.filter(slug=category).first() if category else None
    content = sanitize_image(image)
    item = PortfolioImage(
        provider=profile,
        caption=caption[:160],
        category=category_obj,
        sort_order=profile.portfolio.count(),
    )
    item.image.save(str(content.name), content, save=False)
    item.save()
    return Status(201, item)


@router.delete("/portfolio/{image_id}", response=OkOut, summary="Remove a picture")
def delete_portfolio_image(request: HttpRequest, image_id: int):
    """Remove a portfolio picture."""
    item = require_provider(request).portfolio.filter(pk=image_id).first()
    if item is None:
        raise NotFound()
    item.image.delete(save=False)
    item.delete()
    return {"ok": True}


# --- Dashboard summary ------------------------------------------------------------------


class DashboardOut(Schema):
    status: str
    pending_requests: int
    awaiting_payment: int
    upcoming: int
    completed: int
    open_disputes: int
    rating_avg: float
    rating_count: int
    earnings: dict[str, int]
    profile_checklist: dict[str, bool]


@router.get("/dashboard", response=DashboardOut, summary="Business overview")
def dashboard(request: HttpRequest):
    """Overview for the signed-in professional: profile status and checklist, bookings by stage,
    open disputes, earnings and rating.
    """
    from maalem.bookings.models import BookingStatus
    from maalem.payments.services import earnings_summary

    profile = _profile(request)
    counts = profile.bookings.aggregate(
        pending=Count("pk", filter=Q(status=BookingStatus.PENDING)),
        awaiting=Count("pk", filter=Q(status=BookingStatus.AWAITING_PAYMENT)),
        upcoming=Count(
            "pk",
            filter=Q(
                status__in=[BookingStatus.CONFIRMED, BookingStatus.IN_PROGRESS],
                scheduled_end__gte=timezone.now(),
            ),
        ),
        completed=Count("pk", filter=Q(status=BookingStatus.COMPLETED)),
        disputed=Count("pk", filter=Q(status=BookingStatus.DISPUTED)),
    )
    return {
        "status": profile.status,
        "pending_requests": counts["pending"],
        "awaiting_payment": counts["awaiting"],
        "upcoming": counts["upcoming"],
        "completed": counts["completed"],
        "open_disputes": counts["disputed"],
        "rating_avg": float(profile.rating_avg),
        "rating_count": profile.rating_count,
        "earnings": earnings_summary(profile),
        "profile_checklist": {
            "bio": bool(profile.bio),
            "avatar": bool(profile.avatar),
            "services": any(s.is_active for s in profile.services.all()),
            "availability": bool(profile.availability_rules.all()),
            "portfolio": bool(profile.portfolio.all()),
            "payout_account": bool(profile.payout_rib),
        },
    }
