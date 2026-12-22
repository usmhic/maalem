"""Cities and districts the platform serves."""

from django.db import models

from maalem.core.models import LocalizedNameMixin


class City(LocalizedNameMixin):
    """A city where Maalem operates. Only active cities are visible to users.

    The launch city is Tangier; adding a city is a data change (admin or migration),
    not a code change.
    """

    slug = models.SlugField(unique=True)
    timezone = models.CharField(max_length=64, default="Africa/Casablanca")
    latitude = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)
    longitude = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)
    is_active = models.BooleanField(default=False)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ["sort_order", "name_fr"]
        verbose_name_plural = "cities"


class District(LocalizedNameMixin):
    """A district of a city, used to match customers with the professionals who serve it."""

    city = models.ForeignKey(City, on_delete=models.CASCADE, related_name="districts")
    slug = models.SlugField()
    is_active = models.BooleanField(default=True)

    class Meta:
        ordering = ["name_fr"]
        constraints = [models.UniqueConstraint(fields=["city", "slug"], name="unique_district_slug_per_city")]
