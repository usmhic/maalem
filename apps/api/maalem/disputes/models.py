"""Disputes opened on bookings and their messages."""

from django.conf import settings
from django.db import models

from maalem.core.models import TimeStampedModel


class DisputeReason(models.TextChoices):
    """Why a dispute was opened."""

    NO_SHOW = "no_show", "The professional did not come"
    POOR_QUALITY = "poor_quality", "Work not done properly"
    INCOMPLETE = "incomplete", "Work not finished"
    DAMAGE = "damage", "Damage caused"
    OVERCHARGE = "overcharge", "Asked to pay more than agreed"
    CUSTOMER_ISSUE = "customer_issue", "Problem with the customer"
    OTHER = "other", "Other"


class DisputeStatus(models.TextChoices):
    """Progress of a dispute."""

    OPEN = "open", "Open"
    UNDER_REVIEW = "under_review", "Under review"
    RESOLVED = "resolved", "Resolved"


class DisputeResolution(models.TextChoices):
    """How staff resolved a dispute: full refund, partial refund, or payment released to the professional."""

    FULL_REFUND = "full_refund", "Full refund to the customer"
    PARTIAL_REFUND = "partial_refund", "Partial refund to the customer"
    RELEASE = "release", "Payment released to the professional"


class Dispute(TimeStampedModel):
    """A dispute on a booking, handled by staff. The booking's previous status is kept to restore
    it.
    """

    booking = models.OneToOneField("bookings.Booking", on_delete=models.PROTECT, related_name="dispute")
    opened_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="+")
    reason = models.CharField(max_length=20, choices=DisputeReason.choices)
    description = models.TextField(max_length=3000)
    status = models.CharField(
        max_length=14, choices=DisputeStatus.choices, default=DisputeStatus.OPEN, db_index=True
    )
    previous_booking_status = models.CharField(max_length=16)
    resolution = models.CharField(max_length=16, choices=DisputeResolution.choices, blank=True)
    refund_amount = models.PositiveIntegerField(default=0, help_text="Centimes.")
    resolution_note = models.TextField(max_length=2000, blank=True)
    resolved_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )
    resolved_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["-created_at"]


class DisputeMessage(models.Model):
    """A message in a dispute, from a participant or staff."""

    dispute = models.ForeignKey(Dispute, on_delete=models.CASCADE, related_name="messages")
    author = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    body = models.TextField(max_length=2000)
    from_staff = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["created_at", "id"]
