"""Base models."""

from django.db import models


class TimeStampedModel(models.Model):
    """Abstract model with ``created_at`` and ``updated_at``."""

    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        abstract = True


def localized(obj: object, field: str) -> str:
    """Value of ``<field>_<language>`` for the current request's language, falling back to French."""
    from .i18n import current_language

    value = getattr(obj, f"{field}_{current_language()}", "")
    return str(value or getattr(obj, f"{field}_fr"))


class LocalizedNameMixin(models.Model):
    """Names in French (required), Arabic, English and Spanish, stored side by side; the API
    picks one per request language and falls back to French when a translation is missing.
    """

    name_fr = models.CharField(max_length=120)
    name_ar = models.CharField(max_length=120)
    name_en = models.CharField(max_length=120, blank=True, default="")
    name_es = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        abstract = True

    def __str__(self) -> str:
        return self.name_fr

    @property
    def name(self) -> str:
        """Name in the current request's language."""
        return localized(self, "name")
