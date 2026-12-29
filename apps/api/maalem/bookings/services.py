"""Booking lifecycle.

::

    pending ──accept──▶ awaiting_payment ──pay──▶ confirmed ──start──▶ in_progress
       │                     │                       │                     │
       ├─decline─▶ declined  ├─expire─▶ expired      ├─complete────────────┴─▶ completed
       ├─expire──▶ expired   └─cancel─▶ cancelled    ├─cancel─▶ cancelled        │
       └─cancel──▶ cancelled                         └─dispute─▶ disputed ◀──────┘
                                                                  │
                                              resolve ──▶ completed | refunded

Free consultations skip ``awaiting_payment``. Every change is recorded as a
``BookingEvent`` and the other party is notified.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timedelta
from typing import TYPE_CHECKING

from django.conf import settings
from django.db import transaction
from django.db.models import F
from django.utils import timezone

from maalem.core.errors import ApiError, Forbidden, InvalidTransition
from maalem.core.money import percent_of
from maalem.notifications.services import notify
from maalem.notifications.templates import WHAT
from maalem.payments import services as payments
from maalem.payments.models import PaymentStatus
from maalem.providers.availability import is_slot_available
from maalem.providers.models import PricingUnit, ProviderProfile, ProviderService

from .models import Booking, BookingEvent, BookingKind, BookingStatus, Quote, QuoteStatus

if TYPE_CHECKING:
    from maalem.accounts.models import User
    from maalem.catalog.models import ServiceCategory
    from maalem.geo.models import District
    from maalem.payments.models import Payment

TRANSITIONS: dict[str, set[str]] = {
    BookingStatus.PENDING: {
        BookingStatus.AWAITING_PAYMENT,
        BookingStatus.CONFIRMED,
        BookingStatus.DECLINED,
        BookingStatus.CANCELLED,
        BookingStatus.EXPIRED,
    },
    BookingStatus.AWAITING_PAYMENT: {
        BookingStatus.CONFIRMED,
        BookingStatus.CANCELLED,
        BookingStatus.EXPIRED,
    },
    BookingStatus.CONFIRMED: {
        BookingStatus.IN_PROGRESS,
        BookingStatus.COMPLETED,
        BookingStatus.CANCELLED,
        BookingStatus.DISPUTED,
    },
    BookingStatus.IN_PROGRESS: {BookingStatus.COMPLETED, BookingStatus.DISPUTED},
    BookingStatus.COMPLETED: {BookingStatus.DISPUTED},
    BookingStatus.DISPUTED: {BookingStatus.COMPLETED, BookingStatus.REFUNDED},
}

START_EARLY_ALLOWANCE = timedelta(hours=3)


def transition(booking: Booking, to: str, actor: User | None = None, note: str = "") -> None:
    """Move a booking to status ``to`` and record a BookingEvent. Raises InvalidTransition if the
    booking's current status does not allow it. The caller saves the booking.
    """
    if to not in TRANSITIONS.get(booking.status, set()):
        raise InvalidTransition()
    BookingEvent.objects.create(
        booking=booking, actor=actor, from_status=booking.status, to_status=to, note=note[:255]
    )
    booking.status = to


def _lock(booking: Booking) -> Booking:
    return (
        Booking.objects.select_for_update(of=("self",))
        .select_related("provider__user", "customer", "provider__city")
        .get(pk=booking.pk)
    )


def _booking_data(booking: Booking, for_provider: bool) -> dict[str, str]:
    path = f"/pro/bookings/{booking.reference}" if for_provider else f"/bookings/{booking.reference}"
    return {"booking": booking.reference, "path": path}


def _require_provider_owner(booking: Booking, user: User) -> None:
    if booking.provider.user_id != user.pk:
        raise Forbidden()


def _require_customer(booking: Booking, user: User) -> None:
    if booking.customer_id != user.pk:
        raise Forbidden()


# --- Creating bookings ------------------------------------------------------------------


@dataclass
class BookingRequest:
    """What a customer asks for: a fixed or quoted service, or a consultation, at a time and
    address.
    """

    provider: ProviderProfile
    kind: str
    scheduled_start: datetime
    district: District
    address_line: str
    description: str
    service: ProviderService | None = None
    category: ServiceCategory | None = None
    quantity: int = 1
    address_details: str = ""
    consultation_mode: str = ""


@dataclass
class PricedRequest:
    """A booking request with its title, category, base price and duration worked out."""

    title: str
    category: ServiceCategory
    pricing_unit: str
    base_amount: int | None
    duration_minutes: int


def price_request(req: BookingRequest) -> PricedRequest:
    """Work out the title, category, base price and duration of a request from the chosen service or
    consultation. Raises ApiError when the professional does not offer what was asked.
    """
    provider = req.provider
    if req.kind == BookingKind.CONSULTATION:
        if not provider.accepts_consultations:
            raise ApiError("consultations_not_offered", "This professional does not offer consultations.")
        category = req.category or (req.service.category if req.service else None)
        if category is None or not provider.categories.filter(pk=category.pk).exists():
            raise ApiError("category_required", "Choose one of the professional's categories.")
        return PricedRequest(
            title=f"Consultation · {category.name_fr}",
            category=category,
            pricing_unit="",
            base_amount=provider.consultation_price,
            duration_minutes=provider.consultation_duration_minutes,
        )

    service = req.service
    if service is None or service.provider_id != provider.pk or not service.is_active:
        raise ApiError("service_unavailable", "This service is not available.")
    unit = service.pricing_unit
    quantity = req.quantity if unit in (PricingUnit.HOURLY, PricingUnit.PER_SQM) else 1
    base = None if unit == PricingUnit.ON_QUOTE else (service.price_amount or 0) * quantity
    duration = 60 * quantity if unit == PricingUnit.HOURLY else service.estimated_duration_minutes
    return PricedRequest(
        title=service.title,
        category=service.category,
        pricing_unit=unit,
        base_amount=base,
        duration_minutes=duration,
    )


def create_booking(customer: User, req: BookingRequest) -> Booking:
    """Create a pending booking after checking the slot is free, the professional is bookable and
    the time respects the lead and advance limits. Notifies the professional.
    """
    priced = price_request(req)
    start = req.scheduled_start
    if timezone.is_naive(start):
        raise ApiError("timezone_required", "scheduled_start must include a timezone offset.")
    end = start + timedelta(minutes=priced.duration_minutes)

    with transaction.atomic():
        # Locking the provider row serialises concurrent bookings for the same professional.
        provider = (
            ProviderProfile.objects.select_for_update(of=("self",))
            .select_related("user", "city")
            .get(pk=req.provider.pk)
        )
        if not provider.is_bookable:
            raise ApiError("provider_unavailable", "This professional is not accepting bookings.")
        if provider.user_id == customer.pk:
            raise ApiError("cannot_book_yourself", "You cannot book your own services.")
        if req.district.city_id != provider.city_id or not req.district.is_active:
            raise ApiError("district_not_served", "This professional does not work in this district.")
        served = provider.districts.all()
        if served.exists() and not served.filter(pk=req.district.pk).exists():
            raise ApiError("district_not_served", "This professional does not work in this district.")
        if not is_slot_available(provider, start, end):
            raise ApiError("slot_unavailable", "This time slot is no longer available.", status=409)

        now = timezone.now()
        booking = Booking.objects.create(
            kind=req.kind,
            customer=customer,
            provider=provider,
            service=req.service if req.kind == BookingKind.SERVICE else None,
            category=priced.category,
            title=priced.title,
            pricing_unit=priced.pricing_unit,
            quantity=req.quantity,
            base_amount=priced.base_amount,
            consultation_mode=req.consultation_mode if req.kind == BookingKind.CONSULTATION else "",
            scheduled_start=start,
            scheduled_end=end,
            district=req.district,
            address_line=req.address_line,
            address_details=req.address_details,
            description=req.description,
            expires_at=min(now + timedelta(hours=settings.BOOKING_RESPONSE_HOURS), start),
        )
        BookingEvent.objects.create(booking=booking, actor=customer, to_status=BookingStatus.PENDING)

        from maalem.messaging.services import get_or_create_conversation

        get_or_create_conversation(customer, provider)
        notify(
            provider.user,
            "booking_requested",
            data=_booking_data(booking, for_provider=True),
            customer=customer.full_name,
            what=WHAT[req.kind],
            date=start,
        )
    return booking


# --- Professional actions -------------------------------------------------------------


def accept_booking(booking: Booking, user: User, amount: int | None = None, note: str = "") -> Booking:
    """Accept a pending request as its professional. Services priced on quote need ``amount``. Free
    bookings become confirmed, others wait for the customer's payment.
    """
    with transaction.atomic():
        booking = _lock(booking)
        _require_provider_owner(booking, user)
        if booking.status != BookingStatus.PENDING:
            raise InvalidTransition()
        if booking.base_amount is None:
            if not amount or amount <= 0:
                raise ApiError("amount_required", "Set a price for this request before accepting it.")
            booking.base_amount = amount
        now = timezone.now()
        booking.accepted_at = now
        booking.provider_note = note
        if booking.base_amount == 0:
            transition(booking, BookingStatus.CONFIRMED, user)
            booking.confirmed_at = now
            booking.expires_at = None
            kind = "booking_confirmed"
        else:
            transition(booking, BookingStatus.AWAITING_PAYMENT, user)
            booking.expires_at = min(
                now + timedelta(hours=settings.BOOKING_PAYMENT_HOURS), booking.scheduled_start
            )
            kind = "booking_accepted"
        booking.save()
        notify(
            booking.customer,
            kind,
            data=_booking_data(booking, for_provider=False),
            provider=booking.provider.display_name,
            reference=booking.reference,
            date=booking.scheduled_start,
        )
    return booking


def decline_booking(booking: Booking, user: User, reason: str = "") -> Booking:
    """Decline a pending request as its professional and notify the customer."""
    with transaction.atomic():
        booking = _lock(booking)
        _require_provider_owner(booking, user)
        transition(booking, BookingStatus.DECLINED, user, reason)
        booking.cancellation_reason = reason
        booking.save()
        notify(
            booking.customer,
            "booking_declined",
            data=_booking_data(booking, for_provider=False),
            provider=booking.provider.display_name,
            reference=booking.reference,
        )
    return booking


def start_booking(booking: Booking, user: User) -> Booking:
    """Mark a confirmed booking as in progress, at most three hours before its start."""
    with transaction.atomic():
        booking = _lock(booking)
        _require_provider_owner(booking, user)
        if timezone.now() < booking.scheduled_start - START_EARLY_ALLOWANCE:
            raise ApiError("too_early", "You can start the job at most 3 hours before it is scheduled.")
        transition(booking, BookingStatus.IN_PROGRESS, user)
        booking.started_at = timezone.now()
        booking.save()
        notify(
            booking.customer,
            "booking_started",
            data=_booking_data(booking, for_provider=False),
            provider=booking.provider.display_name,
            reference=booking.reference,
        )
    return booking


def complete_booking(booking: Booking, user: User, note: str = "") -> Booking:
    """Mark a booking as completed. The professional's earning is released once the customer
    confirms or the dispute window ends.
    """
    with transaction.atomic():
        booking = _lock(booking)
        _require_provider_owner(booking, user)
        if timezone.now() < booking.scheduled_start - START_EARLY_ALLOWANCE:
            raise ApiError("too_early", "This job has not started yet.")
        transition(booking, BookingStatus.COMPLETED, user, note)
        now = timezone.now()
        booking.completed_at = now
        booking.release_at = now + payments.dispute_window(booking)
        if note:
            booking.provider_note = note
        booking.save()
        ProviderProfile.objects.filter(pk=booking.provider_id).update(completed_jobs=F("completed_jobs") + 1)
        notify(
            booking.customer,
            "booking_completed",
            data=_booking_data(booking, for_provider=False),
            provider=booking.provider.display_name,
            reference=booking.reference,
        )
    return booking


# --- Customer actions -------------------------------------------------------------------


def confirm_after_payment(booking: Booking, payment: Payment) -> None:
    """Called by the payment workflow, inside its transaction, with the booking locked."""
    transition(booking, BookingStatus.CONFIRMED, booking.customer, f"payment {payment.reference}")
    booking.confirmed_at = timezone.now()
    booking.expires_at = None
    booking.save()
    payments.create_held_earning(booking, payment)
    for recipient, for_provider in ((booking.customer, False), (booking.provider.user, True)):
        notify(
            recipient,
            "booking_confirmed",
            data=_booking_data(booking, for_provider=for_provider),
            reference=booking.reference,
            date=booking.scheduled_start,
        )


def confirm_completion(booking: Booking, user: User) -> Booking:
    """The customer confirms the job is done: earnings are released immediately."""
    with transaction.atomic():
        booking = _lock(booking)
        _require_customer(booking, user)
        if booking.status != BookingStatus.COMPLETED:
            raise InvalidTransition()
        booking.release_at = timezone.now()
        booking.save(update_fields=["release_at", "updated_at"])
        payments.release_earning(booking)
        BookingEvent.objects.create(
            booking=booking,
            actor=user,
            from_status=booking.status,
            to_status=booking.status,
            note="customer confirmed completion",
        )
    return booking


def cancel_booking(booking: Booking, user: User, reason: str = "") -> Booking:
    """Cancel a booking as its customer or professional. Pending payments are cancelled, and a
    confirmed booking is refunded according to the fee policy.
    """
    with transaction.atomic():
        booking = _lock(booking)
        is_customer = booking.customer_id == user.pk
        is_provider = booking.provider.user_id == user.pk
        if not (is_customer or is_provider):
            raise Forbidden()

        if booking.status in (BookingStatus.PENDING, BookingStatus.AWAITING_PAYMENT):
            booking.payments.filter(status=PaymentStatus.PENDING).update(status=PaymentStatus.CANCELLED)
        elif booking.status == BookingStatus.CONFIRMED:
            _settle_confirmed_cancellation(booking, user, by_customer=is_customer)
        else:
            raise InvalidTransition()

        _record_cancellation(booking, user, reason)
        other, other_is_provider = (booking.provider.user, True) if is_customer else (booking.customer, False)
        notify(
            other,
            "booking_cancelled",
            data=_booking_data(booking, for_provider=other_is_provider),
            reference=booking.reference,
        )
    return booking


STAFF_CANCELLABLE = (BookingStatus.PENDING, BookingStatus.AWAITING_PAYMENT, BookingStatus.CONFIRMED)


def cancel_booking_as_staff(booking: Booking, staff: User, reason: str = "") -> Booking:
    """Cancel a booking that has not started, for its participants. The customer gets everything
    back, fees included, whatever the policy says, and both sides are notified.
    """
    if not staff.is_staff:
        raise Forbidden()
    with transaction.atomic():
        booking = _lock(booking)
        if booking.status not in STAFF_CANCELLABLE:
            raise InvalidTransition()
        booking.payments.filter(status=PaymentStatus.PENDING).update(status=PaymentStatus.CANCELLED)
        if booking.status == BookingStatus.CONFIRMED:
            _settle_confirmed_cancellation(booking, staff, by_customer=False)
        _record_cancellation(booking, staff, reason)
        for recipient, for_provider in ((booking.customer, False), (booking.provider.user, True)):
            notify(
                recipient,
                "booking_cancelled",
                data=_booking_data(booking, for_provider=for_provider),
                reference=booking.reference,
            )
    return booking


def _record_cancellation(booking: Booking, actor: User, reason: str) -> None:
    transition(booking, BookingStatus.CANCELLED, actor, reason)
    booking.cancelled_at = timezone.now()
    booking.cancelled_by = actor
    booking.cancellation_reason = reason[:255]
    booking.save()


def _settle_confirmed_cancellation(booking: Booking, user: User, *, by_customer: bool) -> None:
    payment = payments.successful_payment(booking)
    if payment is None:  # free consultation
        return
    snapshot = payment.fee_policy_snapshot
    free_hours = int(snapshot.get("free_cancellation_hours", 24))
    is_late = booking.scheduled_start - timezone.now() < timedelta(hours=free_hours)
    if by_customer and is_late:
        # Late cancellation: the professional keeps a share of their price as
        # compensation; the service fee is not refunded.
        share = percent_of(payment.base_amount, snapshot.get("late_cancellation_provider_percent", "0"))
        payments.refund_payment(payment, payment.base_amount - share, "Late cancellation", user)
        payments.release_earning(booking, amount=share)
    else:
        payments.refund_payment(payment, payment.total_amount, "Booking cancelled", user)
        payments.reverse_earning(booking)


# --- Quotes -----------------------------------------------------------------------------


def create_quote(
    consultation: Booking,
    user: User,
    *,
    title: str,
    amount: int,
    description: str = "",
    estimated_duration_minutes: int = 60,
    service: ProviderService | None = None,
    valid_days: int = 7,
) -> Quote:
    """Send a quote after a confirmed consultation, as its professional. The quote stays valid for
    ``valid_days``.
    """
    _require_provider_owner(consultation, user)
    if consultation.kind != BookingKind.CONSULTATION or consultation.status not in (
        BookingStatus.CONFIRMED,
        BookingStatus.IN_PROGRESS,
        BookingStatus.COMPLETED,
    ):
        raise InvalidTransition("Quotes can only follow a confirmed consultation.")
    if service is not None and service.provider_id != consultation.provider_id:
        raise Forbidden()
    with transaction.atomic():
        quote = Quote.objects.create(
            consultation=consultation,
            service=service,
            title=title,
            description=description,
            amount=amount,
            estimated_duration_minutes=estimated_duration_minutes,
            valid_until=timezone.now() + timedelta(days=valid_days),
        )
        notify(
            consultation.customer,
            "quote_received",
            data=_booking_data(consultation, for_provider=False),
            provider=consultation.provider.display_name,
            amount=amount,
        )
    return quote


def accept_quote(quote: Quote, user: User, scheduled_start: datetime) -> Booking:
    """Accept a pending quote as the customer and book it at ``scheduled_start``. Creates a booking
    that waits for payment.
    """
    consultation = quote.consultation
    _require_customer(consultation, user)
    if quote.status != QuoteStatus.PENDING or quote.valid_until <= timezone.now():
        raise InvalidTransition("This quote can no longer be accepted.")
    end = scheduled_start + timedelta(minutes=quote.estimated_duration_minutes)
    with transaction.atomic():
        provider = ProviderProfile.objects.select_for_update(of=("self",)).get(pk=consultation.provider_id)
        if not provider.is_bookable:
            raise ApiError("provider_unavailable", "This professional is not accepting bookings.")
        if not is_slot_available(provider, scheduled_start, end):
            raise ApiError("slot_unavailable", "This time slot is no longer available.", status=409)
        now = timezone.now()
        booking = Booking.objects.create(
            kind=BookingKind.SERVICE,
            status=BookingStatus.AWAITING_PAYMENT,
            customer=consultation.customer,
            provider=provider,
            service=quote.service,
            category=consultation.category,
            consultation=consultation,
            title=quote.title,
            pricing_unit=PricingUnit.ON_QUOTE,
            base_amount=quote.amount,
            scheduled_start=scheduled_start,
            scheduled_end=end,
            district=consultation.district,
            address_line=consultation.address_line,
            address_details=consultation.address_details,
            description=quote.description or consultation.description,
            accepted_at=now,
            expires_at=min(now + timedelta(hours=settings.BOOKING_PAYMENT_HOURS), scheduled_start),
        )
        BookingEvent.objects.create(
            booking=booking, actor=user, to_status=BookingStatus.AWAITING_PAYMENT, note=f"quote {quote.pk}"
        )
        quote.status = QuoteStatus.ACCEPTED
        quote.booking = booking
        quote.save(update_fields=["status", "booking", "updated_at"])
        notify(
            provider.user,
            "quote_accepted",
            data=_booking_data(booking, for_provider=True),
            customer=user.full_name,
            reference=booking.reference,
        )
    return booking


def decline_quote(quote: Quote, user: User) -> Quote:
    """Decline a pending quote as the customer."""
    _require_customer(quote.consultation, user)
    if quote.status != QuoteStatus.PENDING:
        raise InvalidTransition()
    quote.status = QuoteStatus.DECLINED
    quote.save(update_fields=["status", "updated_at"])
    return quote


# --- Scheduled maintenance ----------------------------------------------------------------


def expire_stale_bookings(now: datetime | None = None) -> int:
    """Expire bookings that were not answered or paid in time, cancel their pending payments,
    notify the customers and expire outdated quotes. Returns how many bookings expired.
    """
    now = now or timezone.now()
    stale = Booking.objects.filter(
        status__in=[BookingStatus.PENDING, BookingStatus.AWAITING_PAYMENT], expires_at__lte=now
    )
    count = 0
    for booking in stale:
        with transaction.atomic():
            booking = _lock(booking)
            if booking.status not in (BookingStatus.PENDING, BookingStatus.AWAITING_PAYMENT):
                continue
            booking.payments.filter(status=PaymentStatus.PENDING).update(status=PaymentStatus.CANCELLED)
            transition(booking, BookingStatus.EXPIRED, None, "expired")
            booking.save()
            notify(
                booking.customer,
                "booking_expired",
                data=_booking_data(booking, for_provider=False),
                reference=booking.reference,
            )
            count += 1
    Quote.objects.filter(status=QuoteStatus.PENDING, valid_until__lte=now).update(status=QuoteStatus.EXPIRED)
    return count
