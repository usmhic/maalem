"""Payments, refunds, fee policies, professionals' earnings and payouts. Amounts are integer
centimes of MAD.
"""

from decimal import Decimal

from django.conf import settings
from django.core.validators import MaxValueValidator, MinValueValidator
from django.db import models
from django.utils import timezone

from maalem.core.models import TimeStampedModel
from maalem.core.references import payment_reference, payout_reference

PERCENT_VALIDATORS = [MinValueValidator(Decimal(0)), MaxValueValidator(Decimal(100))]


class FeePolicy(TimeStampedModel):
    """Commercial rules applied to payments, editable from the back office.

    The most specific active policy wins: one matching city, category and booking
    kind beats one matching fewer criteria; ``priority`` breaks ties, then the most
    recent ``valid_from``. Payments keep a snapshot of the policy they used.
    """

    name = models.CharField(max_length=120)
    is_active = models.BooleanField(default=True)
    priority = models.SmallIntegerField(default=0)
    valid_from = models.DateTimeField(default=timezone.now)
    valid_until = models.DateTimeField(null=True, blank=True)

    city = models.ForeignKey("geo.City", on_delete=models.CASCADE, null=True, blank=True)
    category = models.ForeignKey("catalog.ServiceCategory", on_delete=models.CASCADE, null=True, blank=True)
    booking_kind = models.CharField(
        max_length=12,
        blank=True,
        choices=[("consultation", "Consultation"), ("service", "Service")],
        help_text="Leave empty to apply to both kinds.",
    )

    # Paid by the customer on top of the professional's price.
    customer_fee_percent = models.DecimalField(
        max_digits=5, decimal_places=2, default=Decimal(0), validators=PERCENT_VALIDATORS
    )
    customer_fee_fixed = models.PositiveIntegerField(default=0, help_text="Centimes.")
    customer_fee_min = models.PositiveIntegerField(default=0, help_text="Centimes.")
    customer_fee_max = models.PositiveIntegerField(null=True, blank=True, help_text="Centimes.")

    # Deducted from the professional's price.
    provider_commission_percent = models.DecimalField(
        max_digits=5, decimal_places=2, default=Decimal(0), validators=PERCENT_VALIDATORS
    )
    provider_commission_fixed = models.PositiveIntegerField(default=0, help_text="Centimes.")

    free_cancellation_hours = models.PositiveSmallIntegerField(
        default=24, help_text="Customers cancelling earlier than this are fully refunded."
    )
    late_cancellation_provider_percent = models.DecimalField(
        max_digits=5,
        decimal_places=2,
        default=Decimal(20),
        validators=PERCENT_VALIDATORS,
        help_text="Share of the professional's price paid to them on a late customer cancellation.",
    )
    dispute_window_hours = models.PositiveSmallIntegerField(
        default=48, help_text="Hours after completion during which the customer can open a dispute."
    )

    class Meta:
        ordering = ["-priority", "-valid_from"]
        verbose_name_plural = "fee policies"

    def __str__(self) -> str:
        return self.name

    def snapshot(self) -> dict[str, object]:
        return {
            "id": self.pk,
            "name": self.name,
            "customer_fee_percent": str(self.customer_fee_percent),
            "customer_fee_fixed": self.customer_fee_fixed,
            "customer_fee_min": self.customer_fee_min,
            "customer_fee_max": self.customer_fee_max,
            "provider_commission_percent": str(self.provider_commission_percent),
            "provider_commission_fixed": self.provider_commission_fixed,
            "free_cancellation_hours": self.free_cancellation_hours,
            "late_cancellation_provider_percent": str(self.late_cancellation_provider_percent),
            "dispute_window_hours": self.dispute_window_hours,
        }


class PaymentStatus(models.TextChoices):
    """State of a payment at the gateway."""

    PENDING = "pending", "Pending"
    SUCCEEDED = "succeeded", "Succeeded"
    FAILED = "failed", "Failed"
    CANCELLED = "cancelled", "Cancelled"
    REFUNDED = "refunded", "Refunded"
    PARTIALLY_REFUNDED = "partially_refunded", "Partially refunded"


class Payment(TimeStampedModel):
    """A customer's payment for a booking, with the fees and the fee policy it was made under."""

    reference = models.CharField(max_length=20, unique=True, default=payment_reference, editable=False)
    booking = models.ForeignKey("bookings.Booking", on_delete=models.PROTECT, related_name="payments")
    customer = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="+")
    gateway = models.CharField(max_length=20)
    status = models.CharField(
        max_length=20, choices=PaymentStatus.choices, default=PaymentStatus.PENDING, db_index=True
    )
    currency = models.CharField(max_length=3, default="MAD")

    base_amount = models.PositiveIntegerField()
    customer_fee = models.PositiveIntegerField()
    total_amount = models.PositiveIntegerField()
    provider_commission = models.PositiveIntegerField()
    provider_net = models.PositiveIntegerField()
    refunded_amount = models.PositiveIntegerField(default=0)

    fee_policy = models.ForeignKey(FeePolicy, on_delete=models.SET_NULL, null=True, blank=True)
    fee_policy_snapshot = models.JSONField(default=dict)

    gateway_transaction_id = models.CharField(max_length=64, blank=True)
    gateway_payload = models.JSONField(default=dict, blank=True)
    failure_reason = models.CharField(max_length=255, blank=True)
    paid_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self) -> str:
        return self.reference

    @property
    def refundable_amount(self) -> int:
        return self.total_amount - self.refunded_amount


class RefundStatus(models.TextChoices):
    """State of a refund at the gateway."""

    SUCCEEDED = "succeeded", "Succeeded"
    MANUAL_REQUIRED = "manual_required", "To be processed manually"
    FAILED = "failed", "Failed"


class Refund(TimeStampedModel):
    """A full or partial refund of a payment."""

    payment = models.ForeignKey(Payment, on_delete=models.PROTECT, related_name="refunds")
    amount = models.PositiveIntegerField()
    reason = models.CharField(max_length=255)
    status = models.CharField(max_length=16, choices=RefundStatus.choices)
    gateway_reference = models.CharField(max_length=64, blank=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )


class EarningStatus(models.TextChoices):
    """State of a professional's earning: held until the job is settled, then available, paid out or
    reversed.
    """

    HELD = "held", "Held until the job is done"
    AVAILABLE = "available", "Available for payout"
    PAID_OUT = "paid_out", "Paid out"
    REVERSED = "reversed", "Reversed (refunded)"


class Earning(TimeStampedModel):
    """What a professional earns from one booking, after commission."""

    booking = models.OneToOneField("bookings.Booking", on_delete=models.PROTECT, related_name="earning")
    provider = models.ForeignKey(
        "providers.ProviderProfile", on_delete=models.PROTECT, related_name="earnings"
    )
    payment = models.ForeignKey(Payment, on_delete=models.PROTECT, related_name="+")
    amount = models.PositiveIntegerField()
    status = models.CharField(max_length=10, choices=EarningStatus.choices, default=EarningStatus.HELD)
    available_at = models.DateTimeField(null=True, blank=True)
    payout = models.ForeignKey(
        "Payout", on_delete=models.SET_NULL, null=True, blank=True, related_name="earnings"
    )

    class Meta:
        ordering = ["-created_at"]


class PayoutStatus(models.TextChoices):
    """State of a payout request."""

    REQUESTED = "requested", "Requested"
    PAID = "paid", "Paid"
    REJECTED = "rejected", "Rejected"


class Payout(TimeStampedModel):
    """A professional's request to be paid their available earnings, processed by staff."""

    reference = models.CharField(max_length=12, unique=True, default=payout_reference, editable=False)
    provider = models.ForeignKey(
        "providers.ProviderProfile", on_delete=models.PROTECT, related_name="payouts"
    )
    amount = models.PositiveIntegerField()
    status = models.CharField(max_length=10, choices=PayoutStatus.choices, default=PayoutStatus.REQUESTED)
    account_holder = models.CharField(max_length=120)
    rib = models.CharField(max_length=24)
    processed_at = models.DateTimeField(null=True, blank=True)
    processed_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )
    note = models.CharField(max_length=255, blank=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self) -> str:
        return self.reference
