import secrets

# Crockford-style alphabet without easily confused characters (0/O, 1/I/L, U).
ALPHABET = "23456789ABCDEFGHJKMNPQRSTVWXYZ"


def random_code(length: int) -> str:
    return "".join(secrets.choice(ALPHABET) for _ in range(length))


def booking_reference() -> str:
    return f"MLM-{random_code(6)}"


def payment_reference() -> str:
    return f"PAY{random_code(17)}"


def payout_reference() -> str:
    return f"OUT-{random_code(8)}"
