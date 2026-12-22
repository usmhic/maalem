"""Bookings, their status history and quotes."""

from django.conf import settings
from django.db import models

from maalem.core.models import TimeStampedModel
from maalem.core.references import booking_reference
from maalem.providers.models import ConsultationMode, PricingUnit


class BookingKind(models.TextChoices):
    """A visit for a service, or a consultation that may lead to a quote."""

    CONSULTATION = "consultation", "Consultation"
    SERVICE = "service", "Service"


class BookingStatus(models.TextChoices):
    """Lifecycle of a booking: pending, awaiting payment, confirmed, in progress, completed, or one
    of the end states.
    """

    PENDING = "pending", "Waiting for the professional"
    AWAITING_PAYMENT = "awaiting_payment", "Waiting for payment"
    CONFIRMED = "confirmed", "Confirmed"
    IN_PROGRESS = "in_progress", "In progress"
    COMPLETED = "completed", "Completed"
    DISPUTED = "disputed", "Disputed"
    CANCELLED = "cancelled", "Cancelled"
    DECLINED = "declined", "Declined"
    EXPIRED = "expired", "Expired"
    REFUNDED = "refunded", "Refunded"


# Statuses in which a booking holds the professional's time slot.
SLOT_HOLDING_STATUSES = (
    BookingStatus.PENDING,
    BookingStatus.AWAITING_PAYMENT,
    BookingStatus.CONFIRMED,
    BookingStatus.IN_PROGRESS,
)


class Booking(TimeStampedModel):
    """A customer's booking of a professional at a time and address, with its price and fees."""

    reference = models.CharField(max_length=12, unique=True, default=booking_reference, editable=False)
    kind = models.CharField(max_length=12, choices=BookingKind.choices)
    status = models.CharField(
        max_length=16, choices=BookingStatus.choices, default=BookingStatus.PENDING, db_index=True
    )
    customer = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="bookings")
    provider = models.ForeignKey(
        "providers.ProviderProfile", on_delete=models.PROTECT, related_name="bookings"
    )
    service = models.ForeignKey(
        "providers.ProviderService", on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )
    category = models.ForeignKey("catalog.ServiceCategory", on_delete=models.PROTECT, related_name="+")
    consultation = models.ForeignKey(
        "self",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="follow_ups",
        help_text="The consultation this service booking originates from.",
    )

    # Snapshot of what was booked, so later edits to the service do not change history.
    title = models.CharField(max_length=160)
    pricing_unit = models.CharField(max_length=10, choices=PricingUnit.choices, blank=True)
    quantity = models.PositiveSmallIntegerField(default=1)
    base_amount = models.PositiveIntegerField(
        null=True, blank=True, help_text="Professional's price in centimes; empty until quoted."
    )
    consultation_mode = models.CharField(max_length=8, choices=ConsultationMode.choices, blank=True)

    scheduled_start = models.DateTimeField()
    scheduled_end = models.DateTimeField()
    district = models.ForeignKey("geo.District", on_delete=models.PROTECT, related_name="+")
    address_line = models.CharField(max_length=255)
    address_details = models.CharField(max_length=255, blank=True)
    description = models.TextField(max_length=2000)
    provider_note = models.TextField(max_length=2000, blank=True)

    expires_at = models.DateTimeField(null=True, blank=True)
    accepted_at = models.DateTimeField(null=True, blank=True)
    confirmed_at = models.DateTimeField(null=True, blank=True)
    started_at = models.DateTimeField(null=True, blank=True)
    completed_at = models.DateTimeField(null=True, blank=True)
    release_at = models.DateTimeField(
        null=True, blank=True, help_text="End of the dispute window; earnings are released after it."
    )
    cancelled_at = models.DateTimeField(null=True, blank=True)
    cancelled_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )
    cancellation_reason = models.CharField(max_length=255, blank=True)

    class Meta:
        ordering = ["-scheduled_start"]
        indexes = [
            models.Index(fields=["provider", "scheduled_start"]),
            models.Index(fields=["customer", "-created_at"]),
        ]
        constraints = [
            models.CheckConstraint(
                condition=models.Q(scheduled_start__lt=models.F("scheduled_end")),
                name="booking_start_before_end",
            )
        ]

    def __str__(self) -> str:
        return self.reference

    def is_participant(self, user) -> bool:
        return user.pk in (self.customer_id, self.provider.user_id)


class BookingEvent(models.Model):
    """Append-only audit trail of booking state changes."""

    booking = models.ForeignKey(Booking, on_delete=models.CASCADE, related_name="events")
    actor = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )
    from_status = models.CharField(max_length=16, blank=True)
    to_status = models.CharField(max_length=16)
    note = models.CharField(max_length=255, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["created_at", "id"]


class QuoteStatus(models.TextChoices):
    """State of a quote."""

    PENDING = "pending", "Pending"
    ACCEPTED = "accepted", "Accepted"
    DECLINED = "declined", "Declined"
    EXPIRED = "expired", "Expired"


class Quote(TimeStampedModel):
    """Price estimate sent by a professional after a consultation."""

    consultation = models.ForeignKey(Booking, on_delete=models.CASCADE, related_name="quotes")
    service = models.ForeignKey(
        "providers.ProviderService", on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )
    title = models.CharField(max_length=160)
    description = models.TextField(max_length=2000, blank=True)
    amount = models.PositiveIntegerField(help_text="Centimes (MAD).")
    estimated_duration_minutes = models.PositiveSmallIntegerField(default=60)
    valid_until = models.DateTimeField()
    status = models.CharField(max_length=10, choices=QuoteStatus.choices, default=QuoteStatus.PENDING)
    booking = models.OneToOneField(
        Booking, on_delete=models.SET_NULL, null=True, blank=True, related_name="source_quote"
    )

    class Meta:
        ordering = ["-created_at"]
