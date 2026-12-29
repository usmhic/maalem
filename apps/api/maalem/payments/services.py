"""Payment, refund, earning and payout workflows.

Money flow: the customer pays the platform; the professional's net amount is
recorded as an ``Earning`` that stays *held* until the job is completed and the
dispute window has passed, then becomes *available* and can be paid out by bank
transfer.
"""

from __future__ import annotations

import logging
from datetime import timedelta
from typing import TYPE_CHECKING, Any

from django.conf import settings
from django.core import signing
from django.db import transaction
from django.db.models import Sum
from django.utils import timezone

from maalem.core.errors import ApiError, Forbidden, InvalidTransition
from maalem.notifications.services import notify

from .fees import FeeBreakdown, fees_for
from .gateways import enabled_gateways, get_gateway, get_gateway_for_callback
from .models import (
    Earning,
    EarningStatus,
    FeePolicy,
    Payment,
    PaymentStatus,
    Payout,
    PayoutStatus,
    Refund,
    RefundStatus,
)

if TYPE_CHECKING:
    from maalem.accounts.models import User
    from maalem.bookings.models import Booking
    from maalem.providers.models import ProviderProfile

logger = logging.getLogger(__name__)
CHECKOUT_SALT = "maalem.payments.checkout"


def booking_fees(booking: Booking) -> FeeBreakdown | None:
    """Fees for a booking: the paid snapshot if any, otherwise the current policy."""
    payment = successful_payment(booking)
    if payment is not None:
        return FeeBreakdown(
            payment.base_amount,
            payment.customer_fee,
            payment.total_amount,
            payment.provider_commission,
            payment.provider_net,
            payment.fee_policy,
        )
    if booking.base_amount is None:
        return None
    return fees_for(
        booking.base_amount,
        city_id=booking.provider.city_id,
        category_id=booking.category_id,
        booking_kind=booking.kind,
    )


def successful_payment(booking: Booking) -> Payment | None:
    """Return the booking's latest payment that went through (even if refunded since), or None."""
    return (
        booking.payments.filter(
            status__in=[
                PaymentStatus.SUCCEEDED,
                PaymentStatus.REFUNDED,
                PaymentStatus.PARTIALLY_REFUNDED,
            ]
        )
        .order_by("-paid_at")
        .first()
    )


# --- Checkout -----------------------------------------------------------------------


def start_payment(booking: Booking, user: User, gateway_code: str | None = None) -> Payment:
    """Start a payment for a booking that awaits one, as its customer. Cancels earlier pending
    payments and returns the new pending payment.
    """
    from maalem.bookings.models import Booking, BookingStatus

    code = gateway_code or enabled_gateways()[0]
    get_gateway(code)  # validates availability
    with transaction.atomic():
        booking = Booking.objects.select_for_update().select_related("provider").get(pk=booking.pk)
        if booking.customer_id != user.pk:
            raise Forbidden()
        if booking.status != BookingStatus.AWAITING_PAYMENT or not booking.base_amount:
            raise InvalidTransition("This booking is not waiting for a payment.")
        booking.payments.filter(status=PaymentStatus.PENDING).update(status=PaymentStatus.CANCELLED)
        fees = booking_fees(booking)
        assert fees is not None
        return Payment.objects.create(
            booking=booking,
            customer=user,
            gateway=code,
            base_amount=fees.base_amount,
            customer_fee=fees.customer_fee,
            total_amount=fees.total_amount,
            provider_commission=fees.provider_commission,
            provider_net=fees.provider_net,
            fee_policy=fees.policy,
            fee_policy_snapshot=fees.policy.snapshot() if fees.policy else {},
        )


def checkout_token(payment: Payment) -> str:
    """Signed token that identifies a payment in its checkout link."""
    return signing.dumps(payment.reference, salt=CHECKOUT_SALT)


def checkout_url(payment: Payment) -> str:
    """Public URL of the checkout page of a payment."""
    return f"{settings.PUBLIC_API_URL}/pay/{checkout_token(payment)}/"


def payment_from_token(token: str) -> Payment:
    """Return the payment a checkout token points to. Raises ApiError when the token is invalid or
    expired.
    """
    try:
        reference = signing.loads(token, salt=CHECKOUT_SALT, max_age=settings.CHECKOUT_LINK_MAX_AGE)
    except signing.BadSignature as exc:
        raise ApiError("checkout_link_invalid", "This payment link is invalid or expired.") from exc
    return Payment.objects.select_related("booking", "customer").get(reference=reference)


# --- Gateway results ------------------------------------------------------------------


def mark_payment_succeeded(reference: str, transaction_id: str, payload: dict[str, Any]) -> Payment:
    """Record a successful payment from the gateway, confirm the booking and hold the professional's
    earning. Safe to call more than once for the same payment.
    """
    from maalem.bookings.models import Booking, BookingStatus
    from maalem.bookings.services import confirm_after_payment

    with transaction.atomic():
        payment = Payment.objects.select_for_update().get(reference=reference)
        if payment.status not in (PaymentStatus.PENDING, PaymentStatus.CANCELLED):
            return payment  # already processed: callbacks may be delivered more than once
        payment.status = PaymentStatus.SUCCEEDED
        payment.gateway_transaction_id = transaction_id[:64]
        payment.gateway_payload = payload
        payment.paid_at = timezone.now()
        payment.save()
        booking = Booking.objects.select_for_update().get(pk=payment.booking_id)
        if booking.status == BookingStatus.AWAITING_PAYMENT:
            confirm_after_payment(booking, payment)
        else:
            # Paid too late (expired/cancelled booking) or a duplicate payment.
            refund_payment(payment, payment.total_amount, "Booking no longer payable", actor=None)
    return payment


def mark_payment_failed(reference: str, reason: str, payload: dict[str, Any]) -> Payment:
    """Record a failed payment from the gateway and notify the customer. Ignores payments that are
    no longer pending.
    """
    with transaction.atomic():
        payment = Payment.objects.select_for_update().select_related("booking").get(reference=reference)
        if payment.status != PaymentStatus.PENDING:
            return payment
        payment.status = PaymentStatus.FAILED
        payment.failure_reason = reason[:255]
        payment.gateway_payload = payload
        payment.save()
        notify(
            payment.customer,
            "payment_failed",
            data={"booking": payment.booking.reference, "path": f"/bookings/{payment.booking.reference}"},
            reference=payment.booking.reference,
        )
    return payment


# --- Fee policies ---------------------------------------------------------------------


def save_fee_policy(policy: FeePolicy, data: dict[str, Any]) -> FeePolicy:
    """Create or change the terms of future payments. Payments already made keep theirs."""
    for field, value in data.items():
        setattr(policy, field, value)
    if policy.customer_fee_max is not None and policy.customer_fee_max < policy.customer_fee_min:
        raise ApiError("invalid_fee_policy", "The highest fee is below the lowest.")
    if policy.valid_until is not None and policy.valid_until <= policy.valid_from:
        raise ApiError("invalid_fee_policy", "The policy ends before it starts.")
    policy.save()
    return policy


# --- Refunds ----------------------------------------------------------------------


def refund_payment(payment: Payment, amount: int, reason: str, actor: User | None) -> Refund | None:
    """Refund up to ``amount`` centimes of a payment through its gateway. Returns None when nothing
    is left to refund.
    """
    amount = min(amount, payment.refundable_amount)
    if amount <= 0:
        return None
    result = get_gateway_for_callback(payment.gateway).refund(payment, amount)
    refund = Refund.objects.create(
        payment=payment,
        amount=amount,
        reason=reason[:255],
        status=result.status,
        gateway_reference=result.gateway_reference,
        created_by=actor,
    )
    payment.refunded_amount += amount
    payment.status = (
        PaymentStatus.REFUNDED
        if payment.refunded_amount >= payment.total_amount
        else PaymentStatus.PARTIALLY_REFUNDED
    )
    payment.save(update_fields=["refunded_amount", "status", "updated_at"])
    notify(
        payment.customer,
        "refund_issued",
        data={"booking": payment.booking.reference, "path": f"/bookings/{payment.booking.reference}"},
        amount=amount,
        reference=payment.booking.reference,
    )
    if result.status == RefundStatus.MANUAL_REQUIRED:
        logger.warning("Refund %s requires manual processing at the gateway", refund.pk)
    return refund


def mark_refund_done(refund: Refund, reference: str = "") -> Refund:
    """Record that staff made a refund by hand, at the gateway or by bank transfer."""
    with transaction.atomic():
        refund = Refund.objects.select_for_update().get(pk=refund.pk)
        if refund.status != RefundStatus.MANUAL_REQUIRED:
            raise InvalidTransition("This refund does not wait for anyone.")
        refund.status = RefundStatus.SUCCEEDED
        refund.gateway_reference = reference[:64] or refund.gateway_reference
        refund.save(update_fields=["status", "gateway_reference", "updated_at"])
    return refund


# --- Earnings ---------------------------------------------------------------------


def create_held_earning(booking: Booking, payment: Payment) -> Earning:
    """Create the professional's earning for a paid booking, held until the job is done and the
    dispute window has passed.
    """
    return Earning.objects.create(
        booking=booking, provider=booking.provider, payment=payment, amount=payment.provider_net
    )


def dispute_window(booking: Booking) -> timedelta:
    """How long after completion the customer can open a dispute, from the fee policy the payment
    was made under (48 hours by default).
    """
    payment = successful_payment(booking)
    hours = (payment.fee_policy_snapshot.get("dispute_window_hours") if payment else None) or 48
    return timedelta(hours=int(hours))


def release_earning(booking: Booking, amount: int | None = None) -> None:
    """Make a held earning available for payout, optionally with a new amount. An amount of zero
    reverses it.
    """
    earning = Earning.objects.select_for_update().filter(booking=booking).first()
    if earning is None or earning.status != EarningStatus.HELD:
        return
    if amount is not None:
        earning.amount = amount
    earning.status = EarningStatus.AVAILABLE if earning.amount > 0 else EarningStatus.REVERSED
    earning.available_at = timezone.now()
    earning.save()


def reverse_earning(booking: Booking) -> None:
    """Cancel a held earning, for instance after a full refund."""
    Earning.objects.filter(booking=booking, status=EarningStatus.HELD).update(
        status=EarningStatus.REVERSED, updated_at=timezone.now()
    )


def release_due_earnings(now=None) -> int:
    """Release held earnings of completed bookings whose dispute window is over."""
    from maalem.bookings.models import BookingStatus

    now = now or timezone.now()
    due = Earning.objects.filter(
        status=EarningStatus.HELD,
        booking__status=BookingStatus.COMPLETED,
        booking__release_at__lte=now,
    )
    count = 0
    for earning in due.select_related("booking"):
        with transaction.atomic():
            release_earning(earning.booking)
            count += 1
    return count


def earnings_summary(provider: ProviderProfile) -> dict[str, int]:
    """Totals of a professional's earnings in centimes: held, available, in a requested payout, and
    paid out.
    """

    def total(**filters: Any) -> int:
        return provider.earnings.filter(**filters).aggregate(s=Sum("amount"))["s"] or 0

    return {
        "held": total(status=EarningStatus.HELD),
        "available": total(status=EarningStatus.AVAILABLE, payout__isnull=True),
        "payout_pending": total(status=EarningStatus.AVAILABLE, payout__status=PayoutStatus.REQUESTED),
        "paid_out": total(status=EarningStatus.PAID_OUT),
    }


# --- Payouts ----------------------------------------------------------------------


def request_payout(provider: ProviderProfile) -> Payout:
    """Group every available earning of a professional into a payout request. Needs a bank account
    and at least PAYOUT_MINIMUM_AMOUNT.
    """
    if not (provider.payout_rib and provider.payout_account_holder):
        raise ApiError("payout_account_missing", "Add your bank account (RIB) before requesting a payout.")
    with transaction.atomic():
        earnings = list(
            Earning.objects.select_for_update().filter(
                provider=provider, status=EarningStatus.AVAILABLE, payout__isnull=True
            )
        )
        amount = sum(e.amount for e in earnings)
        if amount < settings.PAYOUT_MINIMUM_AMOUNT:
            raise ApiError(
                "payout_below_minimum",
                f"The minimum payout is {settings.PAYOUT_MINIMUM_AMOUNT // 100} MAD.",
            )
        payout = Payout.objects.create(
            provider=provider,
            amount=amount,
            account_holder=provider.payout_account_holder,
            rib=provider.payout_rib,
        )
        Earning.objects.filter(pk__in=[e.pk for e in earnings]).update(payout=payout)
    return payout


def mark_payout_paid(payout: Payout, staff: User, note: str = "") -> Payout:
    """Mark a requested payout as paid, as staff, and notify the professional."""
    with transaction.atomic():
        payout = Payout.objects.select_for_update().get(pk=payout.pk)
        if payout.status != PayoutStatus.REQUESTED:
            raise InvalidTransition()
        payout.status = PayoutStatus.PAID
        payout.processed_at = timezone.now()
        payout.processed_by = staff
        payout.note = note
        payout.save()
        payout.earnings.update(status=EarningStatus.PAID_OUT)
        notify(
            payout.provider.user,
            "payout_paid",
            data={"path": "/pro/earnings"},
            reference=payout.reference,
            amount=payout.amount,
        )
    return payout


def reject_payout(payout: Payout, staff: User, note: str) -> Payout:
    """Reject a requested payout, as staff. Its earnings become available again."""
    with transaction.atomic():
        payout = Payout.objects.select_for_update().get(pk=payout.pk)
        if payout.status != PayoutStatus.REQUESTED:
            raise InvalidTransition()
        payout.status = PayoutStatus.REJECTED
        payout.processed_at = timezone.now()
        payout.processed_by = staff
        payout.note = note
        payout.save()
        payout.earnings.update(payout=None)
        notify(
            payout.provider.user,
            "payout_rejected",
            data={"path": "/pro/earnings"},
            reference=payout.reference,
            amount=payout.amount,
            note=note,
        )
    return payout
