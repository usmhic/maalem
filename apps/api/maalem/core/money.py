"""Money helpers.

All amounts are integers expressed in centimes of Moroccan dirham (1 MAD = 100 centimes).
Integer arithmetic avoids floating point rounding errors; percentages are applied
with ``Decimal`` and rounded half-up to the nearest centime.
"""

from decimal import ROUND_HALF_UP, Decimal


def percent_of(amount: int, percent: Decimal | int | str) -> int:
    """``percent`` percent of an amount in centimes, rounded half up to the centime."""
    value = Decimal(amount) * Decimal(percent) / Decimal(100)
    return int(value.quantize(Decimal(1), rounding=ROUND_HALF_UP))


def clamp(value: int, minimum: int = 0, maximum: int | None = None) -> int:
    """Limit a value to ``minimum`` and, if given, ``maximum``."""
    value = max(value, minimum)
    if maximum is not None:
        value = min(value, maximum)
    return value


def format_mad(amount: int) -> str:
    """Human-readable French formatting, e.g. 125050 -> "1 250,50 MAD"."""
    dirhams, centimes = divmod(abs(amount), 100)
    sign = "-" if amount < 0 else ""
    grouped = f"{dirhams:,}".replace(",", " ")
    return f"{sign}{grouped},{centimes:02d} MAD"
