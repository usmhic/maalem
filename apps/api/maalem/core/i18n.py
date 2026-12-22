"""Language helpers. The platform speaks French (default), Arabic, English and Spanish."""

from django.utils import translation

SUPPORTED_LANGUAGES = ("fr", "ar", "en", "es")


def normalize_language(value: str | None) -> str:
    """Map a language code or Accept-Language value to a supported language, French by default."""
    code = (value or "").strip().lower()[:2]
    return code if code in SUPPORTED_LANGUAGES else "fr"


def current_language() -> str:
    """Language of the current request: ``fr``, ``ar``, ``en`` or ``es``."""
    return normalize_language(translation.get_language())
