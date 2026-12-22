"""Language helpers. The platform speaks French (default) and Arabic."""

from django.utils import translation

SUPPORTED_LANGUAGES = ("fr", "ar")


def normalize_language(value: str | None) -> str:
    """Map a language code or Accept-Language value to ``fr`` or ``ar``."""
    if value and value.lower().startswith("ar"):
        return "ar"
    return "fr"


def current_language() -> str:
    """Language of the current request, ``fr`` or ``ar``."""
    return normalize_language(translation.get_language())
