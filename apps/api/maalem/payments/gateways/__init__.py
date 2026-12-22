"""Registry of payment gateways enabled by PAYMENT_GATEWAYS."""

from django.conf import settings

from maalem.core.errors import ApiError

from .base import CallbackResult, PaymentGateway, RefundResult
from .cmi import CmiGateway
from .sandbox import SandboxGateway

_REGISTRY: dict[str, type[PaymentGateway]] = {
    SandboxGateway.code: SandboxGateway,
    CmiGateway.code: CmiGateway,
}


def enabled_gateways() -> list[str]:
    """Codes of the enabled gateways, the default first."""
    return [code for code in settings.PAYMENT_GATEWAYS if code in _REGISTRY]


def get_gateway(code: str) -> PaymentGateway:
    """An instance of an enabled gateway. Raises ApiError when it is not enabled."""
    if code not in enabled_gateways():
        raise ApiError("gateway_unavailable", f"Payment method '{code}' is not available.")
    return _REGISTRY[code]()


def get_gateway_for_callback(code: str) -> PaymentGateway:
    """Any known gateway, even one disabled since: callbacks and refunds for
    existing payments must keep working. Raises ``KeyError`` for unknown codes."""
    return _REGISTRY[code]()


def gateway_label(code: str) -> str:
    """Name of a gateway shown to customers."""
    return _REGISTRY[code].label


__all__ = [
    "CallbackResult",
    "PaymentGateway",
    "RefundResult",
    "enabled_gateways",
    "gateway_label",
    "get_gateway",
    "get_gateway_for_callback",
]
