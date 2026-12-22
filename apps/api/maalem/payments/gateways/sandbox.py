"""Sandbox gateway for development, automated tests and staging.

It shows a local checkout page where the payer chooses to succeed or fail the
payment. It is refused in production by the settings module.
"""

from __future__ import annotations

from typing import TYPE_CHECKING

from django.http import HttpRequest, HttpResponse
from django.shortcuts import render

from maalem.core.money import format_mad

from .base import CallbackResult, PaymentGateway, RefundResult

if TYPE_CHECKING:
    from maalem.payments.models import Payment


class SandboxGateway(PaymentGateway):
    """Test gateway whose checkout page lets you approve or refuse a payment. Refused in production."""

    code = "sandbox"
    label = "Sandbox (test payments)"

    def render_checkout(self, request: HttpRequest, payment: Payment, token: str) -> HttpResponse:
        return render(
            request,
            "payments/sandbox_checkout.html",
            {
                "payment": payment,
                "token": token,
                "booking": payment.booking,
                "base": format_mad(payment.base_amount),
                "fee": format_mad(payment.customer_fee),
                "total": format_mad(payment.total_amount),
            },
        )

    def parse_callback(self, data: dict[str, str]) -> CallbackResult:
        outcome = data.get("outcome", "")
        return CallbackResult(
            payment_reference=data.get("reference", ""),
            verified=True,  # only reachable through a signed checkout token
            success=outcome == "success",
            transaction_id=f"SBX-{data.get('reference', '')}",
            failure_reason="" if outcome == "success" else "Declined in sandbox",
        )

    def refund(self, payment: Payment, amount: int) -> RefundResult:
        from maalem.payments.models import RefundStatus

        return RefundResult(status=RefundStatus.SUCCEEDED, gateway_reference=f"SBX-R-{payment.reference}")
