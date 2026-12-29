"""Bookings and quotes, for customers (``/bookings``) and professionals (``/pro/bookings``)."""

from __future__ import annotations

from datetime import timedelta
from typing import TYPE_CHECKING, Any, Literal

from django.conf import settings
from django.db.models import QuerySet
from django.http import HttpRequest
from django.utils import timezone
from ninja import Query, Router, Schema, Status

from maalem.core.auth import current_user, jwt_auth, require_provider
from maalem.core.errors import ApiError, NotFound
from maalem.core.media import absolute_media_url
from maalem.core.pagination import Page, paginate_queryset
from maalem.core.schemas import ReasonIn
from maalem.geo.models import District
from maalem.payments import services as payments
from maalem.payments.fees import FeeBreakdown, fees_for
from maalem.payments.models import EarningStatus
from maalem.providers.api import get_public_provider
from maalem.providers.models import ProviderProfile

from . import services
from .models import Booking, BookingKind, BookingStatus, Quote, QuoteStatus
from .schemas import (
    AcceptIn,
    BookingCreateIn,
    BookingDetailOut,
    BookingDraftIn,
    BookingListOut,
    CheckoutOut,
    CompleteIn,
    EstimateOut,
    PayIn,
    QuoteAcceptIn,
    QuoteIn,
    QuoteOut,
)

if TYPE_CHECKING:
    from maalem.accounts.models import User

router = Router(tags=["bookings"], auth=jwt_auth)
pro_router = Router(tags=["professional dashboard"], auth=jwt_auth)
quotes_router = Router(tags=["bookings"], auth=jwt_auth)

ACTIVE = [
    BookingStatus.PENDING,
    BookingStatus.AWAITING_PAYMENT,
    BookingStatus.CONFIRMED,
    BookingStatus.IN_PROGRESS,
    BookingStatus.DISPUTED,
]
CONTACT_VISIBLE = {
    BookingStatus.CONFIRMED,
    BookingStatus.IN_PROGRESS,
    BookingStatus.COMPLETED,
    BookingStatus.DISPUTED,
}


# --- Serialisation ----------------------------------------------------------------------


def _fees_dict(fees: FeeBreakdown | None) -> dict[str, Any]:
    if fees is None:
        return {"base_amount": None, "customer_fee": None, "total_amount": None}
    return {
        "base_amount": fees.base_amount,
        "customer_fee": fees.customer_fee,
        "total_amount": fees.total_amount,
        "free_cancellation_hours": fees.policy.free_cancellation_hours if fees.policy else None,
    }


def viewer_role(booking: Booking, user: User) -> Literal["customer", "provider", "staff"]:
    if booking.customer_id == user.pk:
        return "customer"
    if booking.provider.user_id == user.pk:
        return "provider"
    return "staff"


def _counterpart(booking: Booking, role: str) -> dict[str, Any]:
    show_contact = booking.status in CONTACT_VISIBLE
    if role == "provider":
        return {"name": booking.customer.full_name, "phone": booking.customer.phone if show_contact else None}
    provider = booking.provider
    return {
        "name": provider.display_name,
        "slug": provider.slug,
        "avatar_url": absolute_media_url(provider.avatar),
        "phone": provider.user.phone if show_contact else None,
    }


def _list_item(booking: Booking, user: User) -> dict[str, Any]:
    role = viewer_role(booking, user)
    fees = payments.booking_fees(booking)
    return {
        "reference": booking.reference,
        "kind": booking.kind,
        "status": booking.status,
        "title": booking.title,
        "category": booking.category,
        "scheduled_start": booking.scheduled_start,
        "scheduled_end": booking.scheduled_end,
        "district": booking.district,
        "counterpart": _counterpart(booking, role),
        "total_amount": fees.total_amount if fees and role != "provider" else booking.base_amount,
        "expires_at": booking.expires_at,
        "created_at": booking.created_at,
    }


def _quote_dict(quote: Quote, booking: Booking) -> dict[str, Any]:
    fees = fees_for(
        quote.amount,
        city_id=booking.provider.city_id,
        category_id=booking.category_id,
        booking_kind=BookingKind.SERVICE,
    )
    return {
        "id": quote.pk,
        "title": quote.title,
        "description": quote.description,
        "amount": quote.amount,
        "estimated_duration_minutes": quote.estimated_duration_minutes,
        "valid_until": quote.valid_until,
        "status": quote.status,
        "booking_reference": quote.booking.reference if quote.booking else None,
        "fees": _fees_dict(fees),
    }


def available_actions(booking: Booking, role: str, now=None) -> list[str]:
    """Actions the user can take on a booking now, given their role and its status."""
    now = now or timezone.now()
    status = booking.status
    earning = getattr(booking, "earning", None)
    held = earning is not None and earning.status == EarningStatus.HELD
    window_open = (
        status == BookingStatus.COMPLETED
        and (booking.release_at is None or booking.release_at > now)
        and (earning is None or held)
    )
    has_dispute = hasattr(booking, "dispute")
    can_dispute = not has_dispute and (
        status in (BookingStatus.CONFIRMED, BookingStatus.IN_PROGRESS) or window_open
    )
    started_window = now >= booking.scheduled_start - services.START_EARLY_ALLOWANCE
    actions: list[str] = []
    if role == "customer":
        if status in (BookingStatus.PENDING, BookingStatus.AWAITING_PAYMENT, BookingStatus.CONFIRMED):
            actions.append("cancel")
        if status == BookingStatus.AWAITING_PAYMENT:
            actions.append("pay")
        if status == BookingStatus.COMPLETED and not hasattr(booking, "review"):
            actions.append("review")
        if window_open and held:
            actions.append("confirm_completion")
    elif role == "provider":
        if status == BookingStatus.PENDING:
            actions += ["accept", "decline"]
        if status in (BookingStatus.AWAITING_PAYMENT, BookingStatus.CONFIRMED):
            actions.append("cancel")
        if status == BookingStatus.CONFIRMED and started_window:
            actions.append("start")
        if status in (BookingStatus.CONFIRMED, BookingStatus.IN_PROGRESS) and started_window:
            actions.append("complete")
        if booking.kind == BookingKind.CONSULTATION and status in (
            BookingStatus.CONFIRMED,
            BookingStatus.IN_PROGRESS,
            BookingStatus.COMPLETED,
        ):
            actions.append("send_quote")
    if role in ("customer", "provider") and can_dispute:
        actions.append("dispute")
    return actions


def booking_detail(booking: Booking, user: User) -> dict[str, Any]:
    """Full view of a booking for one of its participants, with fees, payment, quotes and available
    actions.
    """
    from maalem.messaging.models import Conversation

    role = viewer_role(booking, user)
    fees = payments.booking_fees(booking)
    payment = booking.payments.order_by("-created_at").first()
    earning = getattr(booking, "earning", None)
    show_address = role != "provider" or booking.status != BookingStatus.PENDING
    provider_earning = None
    if role in ("provider", "staff") and fees is not None:
        provider_earning = {
            "commission": fees.provider_commission,
            "net": earning.amount if earning else fees.provider_net,
            "status": earning.status if earning else None,
        }
    conversation = Conversation.objects.filter(
        customer_id=booking.customer_id, provider_id=booking.provider_id
    ).first()
    data = _list_item(booking, user)
    data.update(
        {
            "viewer_role": role,
            "pricing_unit": booking.pricing_unit,
            "quantity": booking.quantity,
            "consultation_mode": booking.consultation_mode,
            "address_line": booking.address_line if show_address else None,
            "address_details": booking.address_details if show_address else None,
            "description": booking.description,
            "provider_note": booking.provider_note,
            "fees": _fees_dict(fees)
            if role != "provider"
            else {
                "base_amount": booking.base_amount,
                "customer_fee": None,
                "total_amount": None,
            },
            "provider_earning": provider_earning,
            "payment_status": payment.status if payment else None,
            "cancellation_reason": booking.cancellation_reason,
            "completed_at": booking.completed_at,
            "release_at": booking.release_at,
            "consultation_reference": booking.consultation.reference if booking.consultation else None,
            "follow_up_references": [b.reference for b in booking.follow_ups.all()],
            "quotes": [_quote_dict(q, booking) for q in booking.quotes.select_related("booking")],
            "events": list(booking.events.all()),
            "review_id": booking.review.pk if hasattr(booking, "review") else None,
            "dispute_id": booking.dispute.pk if hasattr(booking, "dispute") else None,
            "conversation_id": conversation.pk if conversation else None,
            "actions": available_actions(booking, role),
        }
    )
    return data


def _base_queryset() -> QuerySet[Booking]:
    return Booking.objects.select_related(
        "provider__user", "provider__city", "customer", "category", "district", "consultation"
    )


def get_booking_for(user: User, reference: str) -> Booking:
    """A booking by reference that ``user`` takes part in (or any booking for staff). Raises
    NotFound otherwise.
    """
    booking = _base_queryset().filter(reference=reference.upper()).first()
    if booking is None or not (booking.is_participant(user) or user.is_staff):
        raise NotFound("Unknown booking.")
    return booking


def _refresh(booking: Booking) -> Booking:
    return _base_queryset().get(pk=booking.pk)


# --- Customer endpoints -----------------------------------------------------------------


def _build_request(user: User, payload: BookingDraftIn, *, full: bool) -> services.BookingRequest:
    provider = get_public_provider(payload.provider)
    service = None
    if payload.kind == BookingKind.SERVICE:
        service = next((s for s in provider.services.all() if s.pk == payload.service_id), None)
    category = None
    if payload.category:
        category = next((c for c in provider.categories.all() if c.slug == payload.category), None)
    district: District | None = None
    if full:
        assert isinstance(payload, BookingCreateIn)
        district = provider.city.districts.filter(slug=payload.district, is_active=True).first()
        if district is None:
            raise ApiError("unknown_district", "Choose a district of the professional's city.")
    return services.BookingRequest(
        provider=provider,
        kind=payload.kind,
        scheduled_start=payload.scheduled_start,
        district=district,  # type: ignore[arg-type]
        address_line=getattr(payload, "address_line", ""),
        address_details=getattr(payload, "address_details", ""),
        description=getattr(payload, "description", ""),
        service=service,
        category=category,
        quantity=payload.quantity,
        consultation_mode=getattr(payload, "consultation_mode", ""),
    )


@router.post("/estimate", response=EstimateOut, summary="Price preview with fees, before booking")
def estimate(request: HttpRequest, payload: BookingDraftIn):
    """Preview the price and fees of a booking request without creating it. Services priced on quote
    have no price yet.
    """
    req = _build_request(current_user(request), payload, full=False)
    priced = services.price_request(req)
    fees = (
        None
        if priced.base_amount is None
        else fees_for(
            priced.base_amount,
            city_id=req.provider.city_id,
            category_id=priced.category.pk,
            booking_kind=req.kind,
        )
    )
    return {
        "title": priced.title,
        "duration_minutes": priced.duration_minutes,
        "scheduled_end": payload.scheduled_start + timedelta(minutes=priced.duration_minutes),
        "on_quote": priced.base_amount is None,
        "fees": _fees_dict(fees),
    }


@router.post("", response={201: BookingDetailOut}, summary="Request a booking or consultation")
def create(request: HttpRequest, payload: BookingCreateIn):
    """Request a service visit or a consultation from a professional at a free time. The
    professional then accepts or declines it.
    """
    user = current_user(request)
    if payload.kind == BookingKind.CONSULTATION:
        provider = get_public_provider(payload.provider)
        # Honour the customer's choice only if the professional offers it.
        offered = provider.consultation_mode
        if payload.consultation_mode == "" or offered not in ("both", payload.consultation_mode):
            payload.consultation_mode = "remote" if offered == "remote" else "on_site"
    booking = services.create_booking(user, _build_request(user, payload, full=True))
    return Status(201, booking_detail(_refresh(booking), user))


class BookingListFilters(Schema):
    page: int = 1
    scope: Literal["active", "past", "all"] = "all"
    status: str | None = None
    kind: Literal["service", "consultation"] | None = None


def _filter(qs: QuerySet[Booking], filters: BookingListFilters) -> QuerySet[Booking]:
    if filters.scope == "active":
        qs = qs.filter(status__in=ACTIVE).order_by("scheduled_start")
    elif filters.scope == "past":
        qs = qs.exclude(status__in=ACTIVE).order_by("-scheduled_start")
    if filters.status:
        qs = qs.filter(status=filters.status)
    if filters.kind:
        qs = qs.filter(kind=filters.kind)
    return qs


@router.get("", response=Page[BookingListOut], summary="My bookings (as a customer)")
def list_mine(request: HttpRequest, filters: Query[BookingListFilters]):
    """The signed-in customer's bookings, filtered by status. Paginated."""
    user = current_user(request)
    qs = _filter(_base_queryset().filter(customer=user), filters)
    return paginate_queryset(qs, max(filters.page, 1), lambda b: _list_item(b, user))


@router.get("/{reference}", response=BookingDetailOut, summary="Booking details")
def detail(request: HttpRequest, reference: str):
    """A booking the signed-in user takes part in."""
    user = current_user(request)
    return booking_detail(get_booking_for(user, reference), user)


@router.post("/{reference}/cancel", response=BookingDetailOut, summary="Cancel (customer or professional)")
def cancel(request: HttpRequest, reference: str, payload: ReasonIn):
    """Cancel a booking as its customer or professional. A paid booking is refunded according to the
    fee policy.
    """
    user = current_user(request)
    booking = services.cancel_booking(get_booking_for(user, reference), user, payload.reason[:255])
    return booking_detail(_refresh(booking), user)


@router.post("/{reference}/pay", response=CheckoutOut, summary="Start the payment")
def pay(request: HttpRequest, reference: str, payload: PayIn):
    """Start paying an accepted booking and get the checkout URL to open. Poll the payment
    afterwards for its result.
    """
    user = current_user(request)
    payment = payments.start_payment(get_booking_for(user, reference), user, payload.gateway)
    return {
        "payment_reference": payment.reference,
        "checkout_url": payments.checkout_url(payment),
        "total_amount": payment.total_amount,
        "expires_in": settings.CHECKOUT_LINK_MAX_AGE,
    }


@router.post(
    "/{reference}/confirm-completion",
    response=BookingDetailOut,
    summary="Confirm the job is done (releases the payment to the professional)",
)
def confirm_completion(request: HttpRequest, reference: str):
    """Confirm, as the customer, that a completed job was done. This releases the payment to the
    professional before the dispute window ends.
    """
    user = current_user(request)
    booking = services.confirm_completion(get_booking_for(user, reference), user)
    return booking_detail(_refresh(booking), user)


# --- Quotes (customer side) -------------------------------------------------------------


def _quote_for_customer(user: User, quote_id: int) -> Quote:
    quote = (
        Quote.objects.select_related("consultation__provider__user", "consultation__customer")
        .filter(pk=quote_id, consultation__customer=user)
        .first()
    )
    if quote is None:
        raise NotFound("Unknown quote.")
    return quote


@quotes_router.post("/{quote_id}/accept", response=BookingDetailOut, summary="Accept a quote and book")
def accept_quote(request: HttpRequest, quote_id: int, payload: QuoteAcceptIn):
    """Accept a quote and book the job at a free time. The new booking waits for payment."""
    user = current_user(request)
    if timezone.is_naive(payload.scheduled_start):
        raise ApiError("timezone_required", "scheduled_start must include a timezone offset.")
    booking = services.accept_quote(_quote_for_customer(user, quote_id), user, payload.scheduled_start)
    return booking_detail(_refresh(booking), user)


@quotes_router.post("/{quote_id}/decline", response=QuoteOut, summary="Decline a quote")
def decline_quote(request: HttpRequest, quote_id: int):
    """Decline a quote."""
    user = current_user(request)
    quote = services.decline_quote(_quote_for_customer(user, quote_id), user)
    return _quote_dict(quote, quote.consultation)


# --- Professional endpoints ---------------------------------------------------------------


def _pro_booking(request: HttpRequest, reference: str) -> tuple[ProviderProfile, Booking]:
    profile = require_provider(request)
    booking = _base_queryset().filter(reference=reference.upper(), provider=profile).first()
    if booking is None:
        raise NotFound("Unknown booking.")
    return profile, booking


@pro_router.get("", response=Page[BookingListOut], summary="Requests and bookings I received")
def pro_list(request: HttpRequest, filters: Query[BookingListFilters]):
    """Requests and bookings the signed-in professional received, filtered by status. Paginated."""
    profile = require_provider(request)
    user = current_user(request)
    qs = _filter(_base_queryset().filter(provider=profile), filters)
    return paginate_queryset(qs, max(filters.page, 1), lambda b: _list_item(b, user))


@pro_router.get("/{reference}", response=BookingDetailOut, summary="Booking details (professional)")
def pro_detail(request: HttpRequest, reference: str):
    """A booking of the signed-in professional."""
    _, booking = _pro_booking(request, reference)
    return booking_detail(booking, current_user(request))


@pro_router.post("/{reference}/accept", response=BookingDetailOut, summary="Accept a request")
def pro_accept(request: HttpRequest, reference: str, payload: AcceptIn):
    """Accept a pending request. Services priced on quote need an amount."""
    _, booking = _pro_booking(request, reference)
    user = current_user(request)
    booking = services.accept_booking(booking, user, payload.amount, payload.note)
    return booking_detail(_refresh(booking), user)


@pro_router.post("/{reference}/decline", response=BookingDetailOut, summary="Decline a request")
def pro_decline(request: HttpRequest, reference: str, payload: ReasonIn):
    """Decline a pending request, optionally with a reason."""
    _, booking = _pro_booking(request, reference)
    user = current_user(request)
    booking = services.decline_booking(booking, user, payload.reason[:255])
    return booking_detail(_refresh(booking), user)


@pro_router.post("/{reference}/start", response=BookingDetailOut, summary="Start the job")
def pro_start(request: HttpRequest, reference: str):
    """Mark a confirmed booking as started, at most three hours before it is scheduled."""
    _, booking = _pro_booking(request, reference)
    user = current_user(request)
    return booking_detail(_refresh(services.start_booking(booking, user)), user)


@pro_router.post("/{reference}/complete", response=BookingDetailOut, summary="Mark the job as done")
def pro_complete(request: HttpRequest, reference: str, payload: CompleteIn):
    """Mark a job as done. The customer can then confirm it or open a dispute."""
    _, booking = _pro_booking(request, reference)
    user = current_user(request)
    return booking_detail(_refresh(services.complete_booking(booking, user, payload.note)), user)


@pro_router.post("/{reference}/quotes", response={201: QuoteOut}, summary="Send a quote after a consultation")
def pro_quote(request: HttpRequest, reference: str, payload: QuoteIn):
    """Send the customer a quote after a confirmed consultation."""
    profile, booking = _pro_booking(request, reference)
    service = None
    if payload.service_id is not None:
        service = profile.services.filter(pk=payload.service_id).first()
        if service is None:
            raise NotFound("Unknown service.")
    quote = services.create_quote(
        booking,
        current_user(request),
        title=payload.title,
        amount=payload.amount,
        description=payload.description,
        estimated_duration_minutes=payload.estimated_duration_minutes,
        service=service,
        valid_days=payload.valid_days,
    )
    return Status(201, _quote_dict(quote, booking))


__all__ = ["QuoteStatus", "booking_detail", "get_booking_for", "pro_router", "quotes_router", "router"]
