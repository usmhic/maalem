from django.utils import translation

SUPPORTED_LANGUAGES = ("fr", "ar")


def normalize_language(value: str | None) -> str:
    if value and value.lower().startswith("ar"):
        return "ar"
    return "fr"


def current_language() -> str:
    return normalize_language(translation.get_language())
