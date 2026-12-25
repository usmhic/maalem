"""Rate limits that count each action on its own.

Django Ninja keys its limits by visitor only, so every endpoint would share one counter: a few
session refreshes would use up the sign-ins a visitor is allowed.
"""

from ninja.throttling import AnonRateThrottle, AuthRateThrottle


class VisitorLimit(AnonRateThrottle):
    """At most ``rate`` calls of ``action`` for each address, for people who are not signed in."""

    def __init__(self, action: str, rate: str) -> None:
        self.scope = f"anon_{action}"
        super().__init__(rate)


class AccountLimit(AuthRateThrottle):
    """At most ``rate`` calls of ``action`` for each signed-in account."""

    def __init__(self, action: str, rate: str) -> None:
        self.scope = f"auth_{action}"
        super().__init__(rate)
