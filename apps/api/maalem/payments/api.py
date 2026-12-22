"""Payment history for customers; earnings and payouts for professionals."""

from datetime import datetime

from django.http import HttpRequest
from ninja import Router, Schema, Status
from ninja.pagination import PageNumberPagination, paginate

from maalem.core.auth import current_user, jwt_auth, require_provider
from maalem.core.errors import NotFound

from . import services
from .models import Payment

router = Router(tags=["payments"], auth=jwt_auth)
pro_router = Router(tags=["professional dashboard"], auth=jwt_auth)


class PaymentOut(Schema):
    reference: str
    booking_reference: str
    booking_title: str
    gateway: str
    status: str
    currency: str
    base_amount: int
    customer_fee: int
    total_amount: int
    refunded_amount: int
    paid_at: datetime | None
    created_at: datetime

    @staticmethod
    def resolve_booking_reference(obj: Payment) -> str:
        return obj.booking.reference

    @staticmethod
    def resolve_booking_title(obj: Payment) -> str:
        return obj.booking.title


class EarningOut(Schema):
    booking_reference: str
    booking_title: str
    gross_amount: int
    commission: int
    amount: int
    status: str
    available_at: datetime | None
    payout_reference: str | None
    created_at: datetime

    @staticmethod
    def resolve_booking_reference(obj) -> str:
        return obj.booking.reference

    @staticmethod
    def resolve_booking_title(obj) -> str:
        return obj.booking.title

    @staticmethod
    def resolve_gross_amount(obj) -> int:
        return obj.payment.base_amount

    @staticmethod
    def resolve_commission(obj) -> int:
        return obj.payment.provider_commission

    @staticmethod
    def resolve_payout_reference(obj) -> str | None:
        return obj.payout.reference if obj.payout_id else None


class EarningsSummaryOut(Schema):
    held: int
    available: int
    payout_pending: int
    paid_out: int
    payout_account_ready: bool


class PayoutOut(Schema):
    reference: str
    amount: int
    status: str
    rib_last4: str
    note: str
    processed_at: datetime | None
    created_at: datetime

    @staticmethod
    def resolve_rib_last4(obj) -> str:
        return obj.rib[-4:]


@router.get("", response=list[PaymentOut], summary="My payments")
@paginate(PageNumberPagination, page_size=20)
def list_payments(request: HttpRequest):
    """The signed-in customer's payments. Paginated."""
    return Payment.objects.filter(customer=current_user(request)).select_related("booking")


@router.get("/{reference}", response=PaymentOut, summary="Payment status (poll after checkout)")
def payment_status(request: HttpRequest, reference: str):
    """A payment of the signed-in customer. Poll it after the checkout page to learn the result."""
    payment = (
        Payment.objects.filter(customer=current_user(request), reference=reference)
        .select_related("booking")
        .first()
    )
    if payment is None:
        raise NotFound("Unknown payment.")
    return payment


@pro_router.get("/earnings/summary", response=EarningsSummaryOut, summary="Earnings totals")
def earnings_summary(request: HttpRequest):
    """Totals of the signed-in professional's earnings, and whether their payout account is set."""
    profile = require_provider(request)
    return {
        **services.earnings_summary(profile),
        "payout_account_ready": bool(profile.payout_rib and profile.payout_account_holder),
    }


@pro_router.get("/earnings", response=list[EarningOut], summary="Earnings per booking")
@paginate(PageNumberPagination, page_size=20)
def list_earnings(request: HttpRequest):
    """Earnings of the signed-in professional, one per paid booking. Paginated."""
    return require_provider(request).earnings.select_related("booking", "payment", "payout")


@pro_router.get("/payouts", response=list[PayoutOut], summary="My payouts")
@paginate(PageNumberPagination, page_size=20)
def list_payouts(request: HttpRequest):
    """Payouts of the signed-in professional. Paginated."""
    return require_provider(request).payouts.all()


@pro_router.post(
    "/payouts", response={201: PayoutOut}, summary="Request a bank transfer of available earnings"
)
def create_payout(request: HttpRequest):
    """Request a bank transfer of every available earning. Needs a payout account and the minimum
    amount.
    """
    return Status(201, services.request_payout(require_provider(request)))
