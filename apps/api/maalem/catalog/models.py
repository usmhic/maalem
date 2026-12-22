"""Service categories offered on the platform."""

from django.db import models

from maalem.core.i18n import current_language
from maalem.core.models import LocalizedNameMixin


class ServiceCategory(LocalizedNameMixin):
    """A kind of service (plumbing, electricity, cleaning...), named in French and Arabic."""

    slug = models.SlugField(unique=True)
    description_fr = models.CharField(max_length=255, blank=True)
    description_ar = models.CharField(max_length=255, blank=True)
    icon = models.CharField(max_length=40, help_text="Icon key understood by the clients.")
    sort_order = models.PositiveSmallIntegerField(default=0)
    is_active = models.BooleanField(default=True)
    # Bounds for the consultation price providers may charge in this category (centimes).
    consultation_price_max = models.PositiveIntegerField(default=20000)

    class Meta:
        ordering = ["sort_order", "name_fr"]
        verbose_name_plural = "service categories"

    @property
    def description(self) -> str:
        if current_language() == "ar" and self.description_ar:
            return self.description_ar
        return self.description_fr
