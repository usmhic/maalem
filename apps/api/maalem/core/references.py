"""Human-readable references for bookings, payments and payouts."""

import secrets

# Crockford-style alphabet without easily confused characters (0/O, 1/I/L, U).
ALPHABET = "23456789ABCDEFGHJKMNPQRSTVWXYZ"


def random_code(length: int) -> str:
    """Random code of ``length`` characters from an alphabet without look-alike characters."""
    return "".join(secrets.choice(ALPHABET) for _ in range(length))


def booking_reference() -> str:
    """New booking reference, like ``MLM-7K2Q9P``."""
    return f"MLM-{random_code(6)}"


def payment_reference() -> str:
    """New payment reference sent to the gateway."""
    return f"PAY{random_code(17)}"


def payout_reference() -> str:
    """New payout reference, like ``OUT-4HX8M2QZ``."""
    return f"OUT-{random_code(8)}"
