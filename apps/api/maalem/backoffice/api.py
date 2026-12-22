"""Back-office endpoints for staff (role: staff).

Day-to-day operations (approving professionals, resolving disputes, paying out
earnings, moderating reviews) are exposed here so they can be done from the web
app. Configuration such as fee policies, cities and categories is managed in the
Django admin at ``/admin/``.
"""

from datetime import datetime, timedelta
from typing import Literal

from django.db.models import Count, Q, Sum
from django.http import HttpRequest
from django.utils import timezone
from ninja import Field, Router, Schema
from ninja.pagination import PageNumberPagination, paginate

from maalem.bookings.models import Booking, BookingStatus
from maalem.core.auth import jwt_auth, require_staff
from maalem.core.errors import NotFound
from maalem.core.schemas import NoteIn
from maalem.disputes import services as disputes
from maalem.disputes.api import DisputeOut, dispute_dict
from maalem.disputes.models import Dispute, DisputeResolution, DisputeStatus
from maalem.payments import services as payments
from maalem.payments.models import Payment, PaymentStatus, Payout, PayoutStatus
from maalem.providers.models import ProviderProfile, ProviderStatus
from maalem.providers.services import approve_provider
from maalem.reviews.models import Review
from maalem.reviews.services import refresh_provider_rating

router = Router(tags=["back office"], auth=jwt_auth)


class StaffProviderOut(Schema):
    slug: str
    display_name: str
    email: str
    phone: str
    city: str
    categories: list[str]
    status: str
    is_verified: bool
    rating_avg: float
    rating_count: int
    completed_jobs: int
    created_at: datetime

    @staticmethod
    def resolve_email(obj: ProviderProfile) -> str:
        return obj.user.email

    @staticmethod
    def resolve_phone(obj: ProviderProfile) -> str:
        return obj.user.phone

    @staticmethod
    def resolve_city(obj: ProviderProfile) -> str:
        return obj.city.slug

    @staticmethod
    def resolve_categories(obj: ProviderProfile) -> list[str]:
        return [c.slug for c in obj.categories.all()]


class StaffPayoutOut(Schema):
    reference: str
    provider_name: str
    provider_slug: str
    amount: int
    status: str
    account_holder: str
    rib: str
    note: str
    processed_at: datetime | None
    created_at: datetime

    @staticmethod
    def resolve_provider_name(obj: Payout) -> str:
        return obj.provider.display_name

    @staticmethod
    def resolve_provider_slug(obj: Payout) -> str:
        return obj.provider.slug


class ResolveIn(Schema):
    resolution: DisputeResolution
    refund_amount: int = Field(0, ge=0)
    note: str = Field("", max_length=2000)


class StatsOut(Schema):
    providers_pending: int
    providers_approved: int
    bookings_last_30_days: int
    completed_last_30_days: int
    gross_volume_last_30_days: int
    platform_revenue_last_30_days: int
    open_disputes: int
    payouts_requested: int
    payouts_requested_amount: int


@router.get("/stats", response=StatsOut, summary="Key figures")
def stats(request: HttpRequest):
    """Key figures for staff: professionals to review, bookings and revenue over 30 days, open
    disputes and requested payouts.
    """
    require_staff(request)
    since = timezone.now() - timedelta(days=30)
    providers = ProviderProfile.objects.aggregate(
        pending=Count("pk", filter=Q(status=ProviderStatus.PENDING)),
        approved=Count("pk", filter=Q(status=ProviderStatus.APPROVED)),
    )
    bookings = Booking.objects.filter(created_at__gte=since).aggregate(
        total=Count("pk"), completed=Count("pk", filter=Q(status=BookingStatus.COMPLETED))
    )
    money = Payment.objects.filter(
        paid_at__gte=since,
        status__in=[PaymentStatus.SUCCEEDED, PaymentStatus.PARTIALLY_REFUNDED],
    ).aggregate(gross=Sum("total_amount"), fee=Sum("customer_fee"), commission=Sum("provider_commission"))
    payouts = Payout.objects.filter(status=PayoutStatus.REQUESTED).aggregate(
        n=Count("pk"), amount=Sum("amount")
    )
    return {
        "providers_pending": providers["pending"],
        "providers_approved": providers["approved"],
        "bookings_last_30_days": bookings["total"],
        "completed_last_30_days": bookings["completed"],
        "gross_volume_last_30_days": money["gross"] or 0,
        "platform_revenue_last_30_days": (money["fee"] or 0) + (money["commission"] or 0),
        "open_disputes": Dispute.objects.exclude(status=DisputeStatus.RESOLVED).count(),
        "payouts_requested": payouts["n"],
        "payouts_requested_amount": payouts["amount"] or 0,
    }


# --- Professionals ----------------------------------------------------------------------


def _provider(slug: str) -> ProviderProfile:
    profile = ProviderProfile.objects.select_related("user", "city").filter(slug=slug).first()
    if profile is None:
        raise NotFound("Unknown professional.")
    return profile


@router.get("/providers", response=list[StaffProviderOut], summary="Professionals by status")
@paginate(PageNumberPagination, page_size=50)
def list_providers(
    request: HttpRequest, status: Literal["pending", "approved", "suspended", "rejected"] = "pending"
):
    """Professionals with a given status, oldest first, for review by staff. Paginated."""
    require_staff(request)
    return (
        ProviderProfile.objects.filter(status=status)
        .select_related("user", "city")
        .prefetch_related("categories")
        .order_by("created_at")
    )


@router.post("/providers/{slug}/approve", response=StaffProviderOut, summary="Publish a professional")
def approve(request: HttpRequest, slug: str):
    """Approve a professional so customers can find and book them. The professional is notified."""
    return approve_provider(_provider(slug), require_staff(request))


@router.post("/providers/{slug}/status", response=StaffProviderOut, summary="Reject or suspend")
def set_status(request: HttpRequest, slug: str, status: Literal["rejected", "suspended"], payload: NoteIn):
    """Reject or suspend a professional's profile."""
    require_staff(request)
    profile = _provider(slug)
    profile.status = status
    profile.save(update_fields=["status", "updated_at"])
    return profile


@router.post("/providers/{slug}/verify", response=StaffProviderOut, summary="Mark identity as verified")
def verify(request: HttpRequest, slug: str, verified: bool = True):
    """Mark a professional's identity as verified, or remove the mark."""
    require_staff(request)
    profile = _provider(slug)
    profile.is_verified = verified
    profile.save(update_fields=["is_verified", "updated_at"])
    return profile


# --- Disputes ------------------------------------------------------------------------------


@router.get("/disputes", response=list[DisputeOut], summary="Disputes to handle")
def list_disputes(request: HttpRequest, open_only: bool = True):
    """Disputes, oldest first, open ones only by default."""
    user = require_staff(request)
    qs = Dispute.objects.select_related("booking").order_by("created_at")
    if open_only:
        qs = qs.exclude(status=DisputeStatus.RESOLVED)
    return [dispute_dict(d, user) for d in qs[:200]]


@router.post("/disputes/{dispute_id}/resolve", response=DisputeOut, summary="Resolve a dispute")
def resolve(request: HttpRequest, dispute_id: int, payload: ResolveIn):
    """Resolve a dispute with a full refund, a partial refund or a release of the payment to the
    professional.
    """
    user = require_staff(request)
    dispute = Dispute.objects.filter(pk=dispute_id).first()
    if dispute is None:
        raise NotFound("Unknown dispute.")
    dispute = disputes.resolve_dispute(dispute, user, payload.resolution, payload.refund_amount, payload.note)
    return dispute_dict(Dispute.objects.select_related("booking").get(pk=dispute.pk), user)


# --- Payouts -------------------------------------------------------------------------------


def _payout(reference: str) -> Payout:
    payout = Payout.objects.select_related("provider__user").filter(reference=reference).first()
    if payout is None:
        raise NotFound("Unknown payout.")
    return payout


@router.get("/payouts", response=list[StaffPayoutOut], summary="Payout requests")
@paginate(PageNumberPagination, page_size=50)
def list_payouts(request: HttpRequest, status: Literal["requested", "paid", "rejected"] = "requested"):
    """Payout requests with a given status, oldest first. Paginated."""
    require_staff(request)
    return Payout.objects.filter(status=status).select_related("provider").order_by("created_at")


@router.post(
    "/payouts/{reference}/paid", response=StaffPayoutOut, summary="Confirm the bank transfer was made"
)
def payout_paid(request: HttpRequest, reference: str, payload: NoteIn):
    """Record that the bank transfer of a payout was made. The professional is notified."""
    return payments.mark_payout_paid(_payout(reference), require_staff(request), payload.note)


@router.post("/payouts/{reference}/reject", response=StaffPayoutOut, summary="Reject a payout request")
def payout_reject(request: HttpRequest, reference: str, payload: NoteIn):
    """Reject a payout request. Its earnings become available again."""
    return payments.reject_payout(_payout(reference), require_staff(request), payload.note)


# --- Reviews ---------------------------------------------------------------------------------


@router.post("/reviews/{review_id}/publish", summary="Hide or show a review")
def publish_review(request: HttpRequest, review_id: int, published: bool):
    """Hide or show a review on the professional's profile."""
    require_staff(request)
    review = Review.objects.filter(pk=review_id).first()
    if review is None:
        raise NotFound("Unknown review.")
    review.is_published = published
    review.save(update_fields=["is_published", "updated_at"])
    refresh_provider_rating(review.provider_id)
    return {"ok": True}
