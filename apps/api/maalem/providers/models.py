"""Professionals: their profile, services, weekly hours, time off and portfolio."""

from django.conf import settings
from django.db import models

from maalem.core.models import TimeStampedModel


class ProviderStatus(models.TextChoices):
    """Review state of a professional's profile. Only approved profiles can be found and booked."""

    PENDING = "pending", "Pending review"
    APPROVED = "approved", "Approved"
    SUSPENDED = "suspended", "Suspended"
    REJECTED = "rejected", "Rejected"


class ConsultationMode(models.TextChoices):
    """Where a consultation takes place."""

    ON_SITE = "on_site", "On site"
    REMOTE = "remote", "Phone or video"
    BOTH = "both", "On site or remote"


class PricingUnit(models.TextChoices):
    """How a service is priced: fixed, per hour, per square metre, or on quote."""

    FIXED = "fixed", "Fixed price"
    HOURLY = "hourly", "Per hour"
    PER_SQM = "per_sqm", "Per square metre"
    ON_QUOTE = "on_quote", "On quote"


class ProviderProfile(TimeStampedModel):
    """A professional's public profile, the districts they serve, their rating and their payout
    account.
    """

    user = models.OneToOneField(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="provider_profile"
    )
    slug = models.SlugField(unique=True, max_length=80)
    display_name = models.CharField(max_length=120)
    headline = models.CharField(max_length=160, blank=True)
    bio = models.TextField(blank=True, max_length=3000)
    city = models.ForeignKey("geo.City", on_delete=models.PROTECT, related_name="providers")
    districts = models.ManyToManyField(
        "geo.District",
        blank=True,
        related_name="providers",
        help_text="Districts served. Leave empty to serve the whole city.",
    )
    categories = models.ManyToManyField("catalog.ServiceCategory", related_name="providers")
    years_experience = models.PositiveSmallIntegerField(default=0)
    languages = models.JSONField(default=list, blank=True, help_text='e.g. ["ar", "fr", "es"]')
    avatar = models.ImageField(upload_to="avatars/", blank=True)

    status = models.CharField(
        max_length=12, choices=ProviderStatus.choices, default=ProviderStatus.PENDING, db_index=True
    )
    is_verified = models.BooleanField(default=False, help_text="Identity documents checked by staff.")
    approved_at = models.DateTimeField(null=True, blank=True)

    accepts_consultations = models.BooleanField(default=True)
    consultation_price = models.PositiveIntegerField(default=0, help_text="Centimes (MAD).")
    consultation_mode = models.CharField(
        max_length=8, choices=ConsultationMode.choices, default=ConsultationMode.ON_SITE
    )
    consultation_duration_minutes = models.PositiveSmallIntegerField(default=30)

    payout_account_holder = models.CharField(max_length=120, blank=True)
    payout_rib = models.CharField(max_length=24, blank=True, help_text="24-digit Moroccan RIB.")

    rating_avg = models.DecimalField(max_digits=3, decimal_places=2, default=0)
    rating_count = models.PositiveIntegerField(default=0)
    completed_jobs = models.PositiveIntegerField(default=0)

    class Meta:
        ordering = ["-rating_avg", "display_name"]

    def __str__(self) -> str:
        return self.display_name

    @property
    def is_bookable(self) -> bool:
        return self.status == ProviderStatus.APPROVED and self.user.is_active


class ProviderService(TimeStampedModel):
    """A service a professional offers, with its price and duration."""

    provider = models.ForeignKey(ProviderProfile, on_delete=models.CASCADE, related_name="services")
    category = models.ForeignKey("catalog.ServiceCategory", on_delete=models.PROTECT)
    title = models.CharField(max_length=120)
    description = models.TextField(blank=True, max_length=2000)
    pricing_unit = models.CharField(max_length=10, choices=PricingUnit.choices)
    price_amount = models.PositiveIntegerField(
        null=True, blank=True, help_text="Centimes (MAD). Empty for 'on quote' services."
    )
    estimated_duration_minutes = models.PositiveSmallIntegerField(default=60)
    is_active = models.BooleanField(default=True)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ["sort_order", "id"]
        constraints = [
            models.CheckConstraint(
                condition=models.Q(pricing_unit="on_quote") | models.Q(price_amount__isnull=False),
                name="service_price_required_unless_on_quote",
            )
        ]

    def __str__(self) -> str:
        return self.title


class AvailabilityRule(models.Model):
    """Weekly recurring working hours in the provider's city timezone."""

    provider = models.ForeignKey(ProviderProfile, on_delete=models.CASCADE, related_name="availability_rules")
    weekday = models.PositiveSmallIntegerField(help_text="0 = Monday … 6 = Sunday")
    start_time = models.TimeField()
    end_time = models.TimeField()

    class Meta:
        ordering = ["weekday", "start_time"]
        constraints = [
            models.CheckConstraint(
                condition=models.Q(start_time__lt=models.F("end_time")), name="availability_start_before_end"
            ),
            models.CheckConstraint(condition=models.Q(weekday__lte=6), name="availability_weekday_range"),
        ]


class TimeOff(models.Model):
    """A period when a professional cannot be booked."""

    provider = models.ForeignKey(ProviderProfile, on_delete=models.CASCADE, related_name="time_off")
    starts_at = models.DateTimeField()
    ends_at = models.DateTimeField()
    reason = models.CharField(max_length=120, blank=True)

    class Meta:
        ordering = ["starts_at"]
        constraints = [
            models.CheckConstraint(
                condition=models.Q(starts_at__lt=models.F("ends_at")), name="timeoff_start_before_end"
            )
        ]


def portfolio_upload_to(instance: PortfolioImage, filename: str) -> str:
    """Storage path of a portfolio picture, under the professional's folder."""
    extension = filename.rsplit(".", 1)[-1].lower()
    from maalem.core.references import random_code

    return f"portfolio/{instance.provider_id}/{random_code(16)}.{extension}"


class PortfolioImage(TimeStampedModel):
    """A picture of a professional's past work."""

    provider = models.ForeignKey(ProviderProfile, on_delete=models.CASCADE, related_name="portfolio")
    image = models.ImageField(upload_to=portfolio_upload_to)
    caption = models.CharField(max_length=160, blank=True)
    category = models.ForeignKey("catalog.ServiceCategory", on_delete=models.SET_NULL, null=True, blank=True)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ["sort_order", "-created_at"]
