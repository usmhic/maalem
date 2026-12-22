"""Browser-facing payment pages and gateway callbacks (outside the JSON API).

Flow: the client app calls ``POST /api/v1/bookings/{ref}/pay`` and opens the
returned ``checkout_url`` (``/pay/<signed token>/``) in a browser. The gateway
notifies ``/pay/callback/<gateway>/`` server-to-server, then the browser comes
back through ``/pay/return/...`` and is redirected to the booking page.
"""

import logging

from django.conf import settings
from django.http import Http404, HttpRequest, HttpResponse, HttpResponseBadRequest
from django.shortcuts import redirect
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_GET, require_http_methods, require_POST

from maalem.core.errors import ApiError

from . import services
from .gateways import get_gateway, get_gateway_for_callback
from .models import Payment, PaymentStatus

logger = logging.getLogger(__name__)


@require_GET
def checkout(request: HttpRequest, token: str) -> HttpResponse:
    """Checkout page of a payment, reached from its signed link. Hands over to the gateway, or back
    to the booking when the payment is no longer pending.
    """
    try:
        payment = services.payment_from_token(token)
    except (ApiError, Payment.DoesNotExist) as exc:
        raise Http404 from exc
    if payment.status != PaymentStatus.PENDING:
        return _back_to_booking(payment)
    response = get_gateway(payment.gateway).render_checkout(request, payment, token)
    response["Cache-Control"] = "no-store"
    return response


@require_POST
def sandbox_submit(request: HttpRequest, token: str) -> HttpResponse:
    """Outcome chosen on the sandbox checkout page (never enabled in production)."""
    try:
        payment = services.payment_from_token(token)
    except (ApiError, Payment.DoesNotExist) as exc:
        raise Http404 from exc
    if payment.gateway != "sandbox":
        raise Http404
    result = get_gateway("sandbox").parse_callback(
        {"reference": payment.reference, "outcome": request.POST.get("outcome", "")}
    )
    _apply(result, {"outcome": request.POST.get("outcome", "")})
    payment.refresh_from_db()
    return _back_to_booking(payment)


@csrf_exempt
@require_POST
def gateway_callback(request: HttpRequest, gateway: str) -> HttpResponse:
    """Server-to-server notification. Signature checks happen in the gateway."""
    try:
        handler = get_gateway_for_callback(gateway)
    except KeyError as exc:
        raise Http404 from exc
    data = {key: request.POST.get(key, "") for key in request.POST}
    result = handler.parse_callback(data)
    if not result.verified:
        logger.warning("Rejected %s callback with an invalid signature", gateway)
        return HttpResponseBadRequest(result.response_body, content_type="text/plain")
    if not Payment.objects.filter(reference=result.payment_reference, gateway=gateway).exists():
        return HttpResponseBadRequest("FAILURE", content_type="text/plain")
    _apply(result, data)
    return HttpResponse(result.response_body, content_type="text/plain")


@csrf_exempt
@require_http_methods(["GET", "POST"])
def payment_return(request: HttpRequest, reference: str, outcome: str) -> HttpResponse:
    """Where the gateway sends the browser back. Never trusted to change state."""
    payment = Payment.objects.select_related("booking").filter(reference=reference).first()
    if payment is None:
        raise Http404
    return _back_to_booking(payment)


def _apply(result, payload: dict[str, str]) -> None:
    safe_payload = {
        k: v for k, v in payload.items() if k.lower() not in {"pan", "cv2", "ecom_payment_card_expdate_year"}
    }
    if result.success:
        services.mark_payment_succeeded(result.payment_reference, result.transaction_id, safe_payload)
    else:
        services.mark_payment_failed(result.payment_reference, result.failure_reason, safe_payload)


def _back_to_booking(payment: Payment) -> HttpResponse:
    outcome = "success" if payment.status == PaymentStatus.SUCCEEDED else "failed"
    if payment.status == PaymentStatus.PENDING:
        outcome = "pending"
    return redirect(f"{settings.PUBLIC_WEB_URL}/bookings/{payment.booking.reference}?payment={outcome}")
