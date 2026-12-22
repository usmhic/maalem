"""API error types.

Every error response has the same JSON shape so clients can localise messages
from the stable ``code`` instead of parsing the English ``detail``::

    {"code": "slot_unavailable", "detail": "This time slot is no longer available.", "errors": []}
"""

from typing import Any


class ApiError(Exception):
    """An error returned to API clients as ``{code, detail, errors}`` with an HTTP status."""

    def __init__(
        self,
        code: str,
        detail: str,
        status: int = 400,
        errors: list[dict[str, Any]] | None = None,
    ) -> None:
        super().__init__(detail)
        self.code = code
        self.detail = detail
        self.status = status
        self.errors = errors or []


class NotFound(ApiError):
    """404: the object does not exist or the user cannot see it."""

    def __init__(self, detail: str = "Not found.") -> None:
        super().__init__("not_found", detail, status=404)


class Forbidden(ApiError):
    """403: the user cannot perform this action."""

    def __init__(self, detail: str = "You do not have permission to perform this action.") -> None:
        super().__init__("forbidden", detail, status=403)


class InvalidTransition(ApiError):
    """409: the action is not allowed in the object's current state."""

    def __init__(self, detail: str = "This action is not allowed in the current state.") -> None:
        super().__init__("invalid_state", detail, status=409)
