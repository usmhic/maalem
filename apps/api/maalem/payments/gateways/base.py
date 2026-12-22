"""Interface every payment gateway implements."""

from __future__ import annotations

from abc import ABC, abstractmethod
from dataclasses import dataclass
from typing import TYPE_CHECKING

from django.http import HttpRequest, HttpResponse

if TYPE_CHECKING:
    from maalem.payments.models import Payment


@dataclass(frozen=True)
class CallbackResult:
    """What a gateway callback says about a payment, and the reply the gateway expects."""

    payment_reference: str
    verified: bool
    success: bool
    transaction_id: str = ""
    failure_reason: str = ""
    # Exact body the gateway expects as an acknowledgement.
    response_body: str = "OK"


@dataclass(frozen=True)
class RefundResult:
    """Outcome of a refund request to a gateway."""

    status: str  # one of RefundStatus values
    gateway_reference: str = ""


class PaymentGateway(ABC):
    """A payment gateway: renders the checkout, verifies callbacks and refunds payments."""

    code: str
    label: str

    @abstractmethod
    def render_checkout(self, request: HttpRequest, payment: Payment, token: str) -> HttpResponse:
        """Return the page that starts the payment (redirect, auto-posting form, ...)."""

    @abstractmethod
    def parse_callback(self, data: dict[str, str]) -> CallbackResult:
        """Verify and interpret a server-to-server payment notification."""

    @abstractmethod
    def refund(self, payment: Payment, amount: int) -> RefundResult:
        """Refund ``amount`` centimes of a captured payment."""


def amount_to_decimal_string(amount: int) -> str:
    """Format centimes as a decimal amount, like ``150.00``."""
    dirhams, centimes = divmod(amount, 100)
    return f"{dirhams}.{centimes:02d}"
