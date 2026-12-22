"""Moroccan phone numbers."""

import re

_DIGITS = re.compile(r"\D+")


def normalize_moroccan_phone(raw: str) -> str:
    """Normalise a Moroccan phone number to E.164 (``+212XXXXXXXXX``).

    Accepts local formats (``0612345678``), international formats with ``00`` or ``+``
    and common separators. Raises ``ValueError`` for anything that is not a valid
    Moroccan mobile (06/07) or landline (05) number.
    """
    digits = _DIGITS.sub("", raw or "")
    if digits.startswith("00212"):
        digits = digits[5:]
    elif digits.startswith("212"):
        digits = digits[3:]
    elif digits.startswith("0"):
        digits = digits[1:]
    if len(digits) != 9 or digits[0] not in "567":
        raise ValueError("Enter a valid Moroccan phone number.")
    return f"+212{digits}"
