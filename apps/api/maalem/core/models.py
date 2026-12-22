"""Base models."""

from django.db import models


class TimeStampedModel(models.Model):
    """Abstract model with ``created_at`` and ``updated_at``."""

    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        abstract = True


class LocalizedNameMixin(models.Model):
    """French and Arabic names stored side by side; the API picks one per request language."""

    name_fr = models.CharField(max_length=120)
    name_ar = models.CharField(max_length=120)

    class Meta:
        abstract = True

    def __str__(self) -> str:
        return self.name_fr

    @property
    def name(self) -> str:
        from .i18n import current_language

        return self.name_ar if current_language() == "ar" and self.name_ar else self.name_fr
