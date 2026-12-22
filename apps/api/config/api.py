"""The versioned JSON API (``/api/v1/``), shared by the web, Android and iOS apps.

Interactive documentation is served at ``/api/v1/docs`` and the OpenAPI schema
at ``/api/v1/openapi.json`` (the clients' typed SDKs are generated from it).
"""

from django.http import Http404, HttpRequest, HttpResponse
from ninja import NinjaAPI
from ninja.errors import AuthenticationError, HttpError, Throttled, ValidationError

from maalem.accounts.api import me_router
from maalem.accounts.api import router as auth_router
from maalem.backoffice.api import router as staff_router
from maalem.bookings.api import pro_router as pro_bookings_router
from maalem.bookings.api import quotes_router
from maalem.bookings.api import router as bookings_router
from maalem.catalog.api import router as catalog_router
from maalem.core.errors import ApiError
from maalem.disputes.api import router as disputes_router
from maalem.messaging.api import router as messaging_router
from maalem.notifications.api import router as notifications_router
from maalem.payments.api import pro_router as pro_payments_router
from maalem.payments.api import router as payments_router
from maalem.providers.api import router as providers_router
from maalem.providers.pro_api import router as pro_router
from maalem.reviews.api import router as reviews_router

DESCRIPTION = """
API of **Maalem**, the open-source marketplace to find, book and pay local service
professionals, across Morocco. Cities come from `GET /cities`, each with its country and
time zone.

* Authentication: `POST /auth/login` returns a short-lived bearer *access token*
  and a rotating *refresh token*. Send `Authorization: Bearer <access token>`.
* Language: send `Accept-Language: fr`, `ar`, `en` or `es`; names and notifications follow
  it, and French is the fallback.
* Money: every amount is an **integer number of centimes of Moroccan dirham (MAD)**.
* Errors share one shape: `{"code": "...", "detail": "...", "errors": [...]}`.
  Clients should switch on `code`, which is stable, and localise the message.
"""

api = NinjaAPI(
    title="Maalem API",
    version="1.0.0",
    description=DESCRIPTION,
    urls_namespace="api-v1",
)

api.add_router("/auth", auth_router)
api.add_router("/me", me_router)
api.add_router("/", catalog_router)
api.add_router("/providers", providers_router)
api.add_router("/pro", pro_router)
api.add_router("/pro/bookings", pro_bookings_router)
api.add_router("/pro", pro_payments_router)
api.add_router("/bookings", bookings_router)
api.add_router("/quotes", quotes_router)
api.add_router("/payments", payments_router)
api.add_router("/", reviews_router)
api.add_router("/", disputes_router)
api.add_router("/conversations", messaging_router)
api.add_router("/notifications", notifications_router)
api.add_router("/staff", staff_router)


def _error(
    request: HttpRequest, status: int, code: str, detail: str, errors: list | None = None
) -> HttpResponse:
    return api.create_response(
        request, {"code": code, "detail": detail, "errors": errors or []}, status=status
    )


@api.exception_handler(ApiError)
def handle_api_error(request: HttpRequest, exc: ApiError) -> HttpResponse:
    return _error(request, exc.status, exc.code, exc.detail, exc.errors)


def _field_path(loc: list | tuple) -> str:
    """("body", "payload", "rules", 0, "weekday") -> "rules.0.weekday"."""
    parts = [str(p) for p in loc[1:]]  # drop the location (body, query, path...)
    if len(parts) > 1:
        parts = parts[1:]  # drop the view argument name
    return ".".join(parts)


@api.exception_handler(ValidationError)
def handle_validation_error(request: HttpRequest, exc: ValidationError) -> HttpResponse:
    errors = [
        {"field": _field_path(e.get("loc", [])), "messages": [e.get("msg", "")], "type": e.get("type")}
        for e in exc.errors
    ]
    return _error(request, 422, "validation_error", "Some fields are invalid.", errors)


@api.exception_handler(AuthenticationError)
def handle_auth_error(request: HttpRequest, exc: AuthenticationError) -> HttpResponse:
    return _error(request, 401, "not_authenticated", "Log in to continue.")


@api.exception_handler(Throttled)
def handle_throttled(request: HttpRequest, exc: Throttled) -> HttpResponse:
    response = _error(request, 429, "too_many_requests", "Too many requests. Try again later.")
    if exc.wait:
        response["Retry-After"] = str(exc.wait)
    return response


@api.exception_handler(Http404)
def handle_404(request: HttpRequest, exc: Http404) -> HttpResponse:
    return _error(request, 404, "not_found", "Not found.")


@api.exception_handler(HttpError)
def handle_http_error(request: HttpRequest, exc: HttpError) -> HttpResponse:
    return _error(request, exc.status_code, "http_error", str(exc))
