"""Dispute workflow.

A participant opens a dispute on a confirmed, in-progress or completed booking
(while the earning is still held). Held money stays frozen until a staff member
resolves the dispute with a full refund, a partial refund or a release to the
professional.
"""

from __future__ import annotations

from typing import TYPE_CHECKING

from django.db import transaction
from django.utils import timezone

from maalem.accounts.models import User
from maalem.bookings.models import Booking, BookingStatus
from maalem.bookings.services import transition
from maalem.core.errors import ApiError, Forbidden, InvalidTransition
from maalem.notifications.services import notify
from maalem.payments import services as payments
from maalem.payments.models import Earning, EarningStatus

from .models import Dispute, DisputeMessage, DisputeResolution, DisputeStatus

if TYPE_CHECKING:
    pass

DISPUTABLE = (BookingStatus.CONFIRMED, BookingStatus.IN_PROGRESS, BookingStatus.COMPLETED)


def _data(dispute: Dispute) -> dict[str, object]:
    return {"dispute": dispute.pk, "booking": dispute.booking.reference, "path": f"/disputes/{dispute.pk}"}


def can_view(dispute: Dispute, user: User) -> bool:
    """Whether ``user`` can see a dispute: staff, or the booking's customer or professional."""
    return user.is_staff or dispute.booking.is_participant(user)


def open_dispute(booking: Booking, user: User, reason: str, description: str) -> Dispute:
    """Open a dispute on a confirmed, in-progress or recently completed booking, as one of its
    participants. Completed bookings can only be disputed while the professional's earning is
    still held.
    """
    with transaction.atomic():
        booking = (
            Booking.objects.select_for_update(of=("self",))
            .select_related("provider__user")
            .get(pk=booking.pk)
        )
        if not booking.is_participant(user):
            raise Forbidden()
        if booking.status not in DISPUTABLE:
            raise InvalidTransition("This booking cannot be disputed.")
        if booking.status == BookingStatus.COMPLETED:
            earning = Earning.objects.filter(booking=booking).first()
            window_over = booking.release_at is not None and booking.release_at <= timezone.now()
            if window_over or (earning is not None and earning.status != EarningStatus.HELD):
                raise ApiError("dispute_window_closed", "The period for opening a dispute is over.")
        if hasattr(booking, "dispute"):
            raise ApiError("dispute_exists", "A dispute already exists for this booking.", status=409)
        dispute = Dispute.objects.create(
            booking=booking,
            opened_by=user,
            reason=reason,
            description=description,
            previous_booking_status=booking.status,
        )
        transition(booking, BookingStatus.DISPUTED, user, f"dispute {dispute.pk}")
        booking.save()
        for recipient in (booking.customer, booking.provider.user):
            notify(recipient, "dispute_opened", data=_data(dispute), reference=booking.reference)
    return dispute


def add_message(dispute: Dispute, user: User, body: str) -> DisputeMessage:
    """Add a message to an open dispute. The first staff message moves it under review."""
    if not can_view(dispute, user):
        raise Forbidden()
    if dispute.status == DisputeStatus.RESOLVED:
        raise InvalidTransition("This dispute is closed.")
    message = DisputeMessage.objects.create(dispute=dispute, author=user, body=body, from_staff=user.is_staff)
    if user.is_staff and dispute.status == DisputeStatus.OPEN:
        dispute.status = DisputeStatus.UNDER_REVIEW
        dispute.save(update_fields=["status", "updated_at"])
    booking = dispute.booking
    for recipient in (booking.customer, booking.provider.user):
        if recipient.pk != user.pk:
            notify(recipient, "dispute_message", data=_data(dispute), reference=booking.reference)
    return message


def resolve_dispute(
    dispute: Dispute, staff: User, resolution: str, refund_amount: int = 0, note: str = ""
) -> Dispute:
    """Resolve a dispute as staff with a full refund, a partial refund or a release of the
    payment, and settle the professional's earning to match.
    """
    if not staff.is_staff:
        raise Forbidden()
    with transaction.atomic():
        dispute = Dispute.objects.select_for_update().get(pk=dispute.pk)
        if dispute.status == DisputeStatus.RESOLVED:
            raise InvalidTransition("This dispute is already resolved.")
        booking = (
            Booking.objects.select_for_update(of=("self",))
            .select_related("provider__user")
            .get(pk=dispute.booking_id)
        )
        payment = payments.successful_payment(booking)

        if resolution == DisputeResolution.FULL_REFUND:
            if payment is None:
                raise ApiError("nothing_to_refund", "This booking was not paid.")
            refund_amount = payment.refundable_amount
            payments.refund_payment(payment, refund_amount, f"Dispute {dispute.pk}", staff)
            payments.reverse_earning(booking)
            transition(booking, BookingStatus.REFUNDED, staff, note)
        elif resolution == DisputeResolution.PARTIAL_REFUND:
            if payment is None:
                raise ApiError("nothing_to_refund", "This booking was not paid.")
            if not 0 < refund_amount < payment.base_amount:
                raise ApiError(
                    "invalid_refund_amount", "A partial refund must be less than the professional's price."
                )
            payments.refund_payment(payment, refund_amount, f"Dispute {dispute.pk}", staff)
            payments.release_earning(booking, amount=max(0, payment.provider_net - refund_amount))
            transition(booking, BookingStatus.COMPLETED, staff, note)
        elif resolution == DisputeResolution.RELEASE:
            refund_amount = 0
            payments.release_earning(booking)
            transition(booking, BookingStatus.COMPLETED, staff, note)
        else:
            raise ApiError("invalid_resolution", "Unknown resolution.")

        now = timezone.now()
        booking.completed_at = booking.completed_at or now
        booking.release_at = now
        booking.save()
        dispute.status = DisputeStatus.RESOLVED
        dispute.resolution = resolution
        dispute.refund_amount = refund_amount
        dispute.resolution_note = note
        dispute.resolved_by = staff
        dispute.resolved_at = now
        dispute.save()
        for recipient in (booking.customer, booking.provider.user):
            notify(recipient, "dispute_resolved", data=_data(dispute), reference=booking.reference)
    return dispute
