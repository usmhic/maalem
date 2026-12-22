"""CMI (Centre Monétique Interbancaire) hosted payment page integration.

CMI is the interbank card processor used by Moroccan banks and accepts MAD
(ISO 4217 numeric code 504). The integration uses the "3D_PAY_HOSTING" store type:

1. The customer's browser posts a signed form to the CMI gateway.
2. CMI calls ``callbackUrl`` server-to-server with the result; we verify the hash
   and answer ``ACTION=POSTAUTH`` to capture an approved pre-authorisation.
3. The browser is sent back to ``okUrl``/``failUrl``.

Hash "ver3": parameters sorted by name (case-insensitive), ``hash`` and
``encoding`` excluded, each value escaped (``\\`` -> ``\\\\``, ``|`` -> ``\\|``), joined
with ``|`` followed by the escaped store key, SHA-512, then base64.

Refunds are done from the CMI merchant back office; the platform records them as
``manual_required`` until staff confirm them.

Validate against your acquiring bank's CMI test environment before going live.
"""

from __future__ import annotations

import base64
import hashlib
import hmac
import secrets
from typing import TYPE_CHECKING

from django.conf import settings
from django.http import HttpRequest, HttpResponse
from django.shortcuts import render

from .base import CallbackResult, PaymentGateway, RefundResult, amount_to_decimal_string

if TYPE_CHECKING:
    from maalem.payments.models import Payment

MAD_ISO_NUMERIC = "504"
_EXCLUDED = {"hash", "encoding"}


def _escape(value: str) -> str:
    return value.replace("\\", "\\\\").replace("|", "\\|")


def compute_hash(params: dict[str, str], store_key: str) -> str:
    """CMI's request and callback signature: SHA-512 over the sorted parameters and the store key,
    base64 encoded.
    """
    keys = sorted((k for k in params if k.lower() not in _EXCLUDED), key=str.lower)
    plain = "|".join(_escape(str(params[k]).strip()) for k in keys) + "|" + _escape(store_key)
    return base64.b64encode(hashlib.sha512(plain.encode("utf-8")).digest()).decode("ascii")


class CmiGateway(PaymentGateway):
    """CMI, the card gateway of Moroccan banks (3-D Secure hosted payment page)."""

    code = "cmi"
    label = "Carte bancaire (CMI)"

    def checkout_fields(self, payment: Payment, language: str) -> dict[str, str]:
        api = settings.PUBLIC_API_URL
        customer = payment.customer
        fields = {
            "clientid": settings.CMI_CLIENT_ID,
            "storetype": "3D_PAY_HOSTING",
            "TranType": "PreAuth",
            "amount": amount_to_decimal_string(payment.total_amount),
            "currency": MAD_ISO_NUMERIC,
            "oid": payment.reference,
            "okUrl": f"{api}/pay/return/{payment.reference}/ok/",
            "failUrl": f"{api}/pay/return/{payment.reference}/fail/",
            "callbackUrl": f"{api}/pay/callback/cmi/",
            "shopurl": settings.PUBLIC_WEB_URL,
            "lang": language if language in ("ar", "en") else "fr",
            "rnd": secrets.token_hex(10),
            "hashAlgorithm": "ver3",
            "encoding": "UTF-8",
            "CallbackResponse": "true",
            "AutoRedirect": "true",
            "BillToName": customer.full_name[:60],
            "email": customer.email,
            "tel": customer.phone,
        }
        fields["HASH"] = compute_hash(fields, settings.CMI_STORE_KEY)
        return fields

    def render_checkout(self, request: HttpRequest, payment: Payment, token: str) -> HttpResponse:
        from maalem.core.i18n import normalize_language

        language = normalize_language(payment.customer.preferred_language)
        return render(
            request,
            "payments/autopost.html",
            {"action": settings.CMI_GATEWAY_URL, "fields": self.checkout_fields(payment, language)},
        )

    def parse_callback(self, data: dict[str, str]) -> CallbackResult:
        reference = data.get("oid", "")
        received = data.get("HASH", "")
        expected = compute_hash({k: v for k, v in data.items() if k != "HASH"}, settings.CMI_STORE_KEY)
        if not received or not hmac.compare_digest(received, expected):
            return CallbackResult(reference, verified=False, success=False, response_body="FAILURE")
        approved = data.get("ProcReturnCode") == "00" and data.get("Response") == "Approved"
        return CallbackResult(
            payment_reference=reference,
            verified=True,
            success=approved,
            transaction_id=data.get("TransId", ""),
            failure_reason="" if approved else data.get("ErrMsg", "Declined")[:255],
            response_body="ACTION=POSTAUTH" if approved else "APPROVED",
        )

    def refund(self, payment: Payment, amount: int) -> RefundResult:
        from maalem.payments.models import RefundStatus

        return RefundResult(status=RefundStatus.MANUAL_REQUIRED)
