"""Back-office endpoints for staff (role: staff): the overview, professionals, bookings,
disputes, money, reviews and the log of what staff did.

Accounts are in ``people_api``; cities, categories and fees in ``setup_api``. The Django
admin at ``/admin/`` stays for what is rarely needed.
"""

from datetime import timedelta
from typing import Literal

from django.db.models import Count, Q, QuerySet, Sum
from django.http import HttpRequest
from django.utils import timezone
from ninja import Query, Router
from ninja.pagination import PageNumberPagination, paginate

from maalem.bookings.api import booking_detail, get_booking_for
from maalem.bookings.models import Booking, BookingStatus
from maalem.bookings.services import STAFF_CANCELLABLE, cancel_booking_as_staff
from maalem.core.auth import jwt_auth, require_staff
from maalem.core.errors import NotFound
from maalem.core.schemas import NoteIn, ReasonIn
from maalem.disputes import services as disputes
from maalem.disputes.api import DisputeOut, dispute_dict
from maalem.disputes.models import Dispute, DisputeStatus
from maalem.payments import services as payments
from maalem.payments.models import Payout, PayoutStatus, Refund, RefundStatus
from maalem.providers.models import ProviderProfile, ProviderStatus
from maalem.providers.services import approve_provider, refuse_provider
from maalem.reviews.api import ReviewOut
from maalem.reviews.models import Review
from maalem.reviews.services import set_review_published

from .models import StaffAction
from .schemas import (
    DayOut,
    ResolveIn,
    ReviewFilters,
    StaffActionOut,
    StaffBookingDetailOut,
    StaffBookingOut,
    StaffPayoutOut,
    StaffProviderOut,
    StaffRefundOut,
    StatsOut,
    TrendIn,
)
from .services import accounts, daily_figures, received_payments, record

router = Router(tags=["back office"], auth=jwt_auth)


# --- Overview ----------------------------------------------------------------------------


@router.get("/stats", response=StatsOut, summary="Key figures")
def stats(request: HttpRequest):
    """Key figures for staff: what waits for someone (professionals to review, open disputes,
    requested payouts, refunds to make by hand), and accounts, bookings and revenue over 30 days.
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
    money = (
        received_payments()
        .filter(paid_at__gte=since)
        .aggregate(gross=Sum("total_amount"), fee=Sum("customer_fee"), commission=Sum("provider_commission"))
    )
    payouts = Payout.objects.filter(status=PayoutStatus.REQUESTED).aggregate(
        n=Count("pk"), amount=Sum("amount")
    )
    people = accounts().aggregate(total=Count("pk"), new=Count("pk", filter=Q(date_joined__gte=since)))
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
        "refunds_to_process": Refund.objects.filter(status=RefundStatus.MANUAL_REQUIRED).count(),
        "accounts": people["total"],
        "accounts_last_30_days": people["new"],
    }


@router.get("/trend", response=list[DayOut], summary="Figures day by day")
def trend(request: HttpRequest, period: Query[TrendIn]):
    """Bookings asked for, new accounts, money paid and the platform's share, one line per day up to
    today.
    """
    require_staff(request)
    return daily_figures(period.days)


@router.get("/activity", response=list[StaffActionOut], summary="What staff did")
@paginate(PageNumberPagination, page_size=50)
def activity(request: HttpRequest):
    """What staff members did in the back office, latest first. Paginated."""
    require_staff(request)
    return StaffAction.objects.select_related("actor")


# --- Professionals ----------------------------------------------------------------------


def _provider(slug: str) -> ProviderProfile:
    profile = ProviderProfile.objects.select_related("user", "city").filter(slug=slug).first()
    if profile is None:
        raise NotFound("Unknown professional.")
    return profile


@router.get("/providers", response=list[StaffProviderOut], summary="Professionals by status")
@paginate(PageNumberPagination, page_size=50)
def list_providers(
    request: HttpRequest,
    status: Literal["pending", "approved", "suspended", "rejected", "all"] = "pending",
    q: str = "",
):
    """Professionals with a given status, oldest first, for review by staff. ``q`` looks in names,
    emails and phones. Paginated.
    """
    require_staff(request)
    found = ProviderProfile.objects.select_related("user", "city").prefetch_related("categories")
    if status != "all":
        found = found.filter(status=status)
    if term := q.strip():
        found = found.filter(
            Q(display_name__icontains=term)
            | Q(user__full_name__icontains=term)
            | Q(user__email__icontains=term)
            | Q(user__phone__icontains=term.replace(" ", ""))
        )
    return found.order_by("created_at")


@router.post("/providers/{slug}/approve", response=StaffProviderOut, summary="Publish a professional")
def approve(request: HttpRequest, slug: str):
    """Approve a professional so customers can find and book them. The professional is notified."""
    staff = require_staff(request)
    profile = approve_provider(_provider(slug), staff)
    record(staff, "provider.approve", profile.display_name)
    return profile


@router.post("/providers/{slug}/status", response=StaffProviderOut, summary="Reject or suspend")
def set_status(request: HttpRequest, slug: str, status: Literal["rejected", "suspended"], payload: NoteIn):
    """Reject or suspend a professional's profile. The note is sent to them."""
    staff = require_staff(request)
    profile = refuse_provider(_provider(slug), status, payload.note)
    record(staff, f"provider.{status}", profile.display_name, payload.note)
    return profile


@router.post("/providers/{slug}/verify", response=StaffProviderOut, summary="Mark identity as verified")
def verify(request: HttpRequest, slug: str, verified: bool = True):
    """Mark a professional's identity as verified, or remove the mark."""
    staff = require_staff(request)
    profile = _provider(slug)
    profile.is_verified = verified
    profile.save(update_fields=["is_verified", "updated_at"])
    record(staff, "provider.verify" if verified else "provider.unverify", profile.display_name)
    return profile


# --- Bookings ----------------------------------------------------------------------------


@router.get("/bookings", response=list[StaffBookingOut], summary="Every booking")
@paginate(PageNumberPagination, page_size=50)
def list_bookings(request: HttpRequest, status: BookingStatus | None = None, q: str = ""):
    """Every booking, latest first. ``q`` looks in references, titles and the names and emails of
    both sides. Paginated.
    """
    require_staff(request)
    found = Booking.objects.select_related("customer", "provider__city", "category").order_by("-created_at")
    if status:
        found = found.filter(status=status)
    if term := q.strip():
        found = found.filter(
            Q(reference__icontains=term)
            | Q(title__icontains=term)
            | Q(customer__full_name__icontains=term)
            | Q(customer__email__icontains=term)
            | Q(provider__display_name__icontains=term)
            | Q(provider__user__email__icontains=term)
        )
    return found


def _booking_for_staff(request: HttpRequest, reference: str) -> dict[str, object]:
    staff = require_staff(request)
    booking = get_booking_for(staff, reference)
    customer, pro = booking.customer, booking.provider
    return {
        **booking_detail(booking, staff),
        "customer": {"name": customer.full_name, "email": customer.email, "phone": customer.phone},
        "professional": {"name": pro.display_name, "email": pro.user.email, "phone": pro.user.phone},
        "payments": list(booking.payments.all()),
        "can_cancel": booking.status in STAFF_CANCELLABLE,
    }


@router.get("/bookings/{reference}", response=StaffBookingDetailOut, summary="Everything about a booking")
def get_booking(request: HttpRequest, reference: str):
    """A booking with both sides' contacts, its payments and its history."""
    return _booking_for_staff(request, reference)


@router.post("/bookings/{reference}/cancel", response=StaffBookingDetailOut, summary="Cancel a booking")
def cancel_booking(request: HttpRequest, reference: str, payload: ReasonIn):
    """Cancel a booking that has not started. The customer gets everything back and both sides are
    told.
    """
    staff = require_staff(request)
    booking = cancel_booking_as_staff(get_booking_for(staff, reference), staff, payload.reason)
    record(staff, "booking.cancel", booking.reference, payload.reason)
    return _booking_for_staff(request, reference)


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
    dispute = Dispute.objects.select_related("booking").get(pk=dispute.pk)
    record(user, f"dispute.{payload.resolution}", dispute.booking.reference, payload.note)
    return dispute_dict(dispute, user)


# --- Money ---------------------------------------------------------------------------------


def _payout(reference: str) -> Payout:
    payout = Payout.objects.select_related("provider__user").filter(reference=reference).first()
    if payout is None:
        raise NotFound("Unknown payout.")
    return payout


@router.get("/payouts", response=list[StaffPayoutOut], summary="Payout requests")
@paginate(PageNumberPagination, page_size=50)
def list_payouts(request: HttpRequest, status: Literal["requested", "paid", "rejected"] = "requested"):
    """Payout requests with a given status: the oldest request first, the latest decision first.
    Paginated.
    """
    require_staff(request)
    order = "created_at" if status == "requested" else "-processed_at"
    return Payout.objects.filter(status=status).select_related("provider").order_by(order)


@router.post(
    "/payouts/{reference}/paid", response=StaffPayoutOut, summary="Confirm the bank transfer was made"
)
def payout_paid(request: HttpRequest, reference: str, payload: NoteIn):
    """Record that the bank transfer of a payout was made. The professional is notified."""
    staff = require_staff(request)
    payout = payments.mark_payout_paid(_payout(reference), staff, payload.note)
    record(staff, "payout.paid", f"{payout.reference}, {payout.provider.display_name}", payload.note)
    return payout


@router.post("/payouts/{reference}/reject", response=StaffPayoutOut, summary="Reject a payout request")
def payout_reject(request: HttpRequest, reference: str, payload: NoteIn):
    """Reject a payout request. Its earnings become available again, and the note is sent to the
    professional.
    """
    staff = require_staff(request)
    payout = payments.reject_payout(_payout(reference), staff, payload.note)
    record(staff, "payout.reject", f"{payout.reference}, {payout.provider.display_name}", payload.note)
    return payout


@router.get("/refunds", response=list[StaffRefundOut], summary="Refunds")
@paginate(PageNumberPagination, page_size=50)
def list_refunds(request: HttpRequest, status: RefundStatus = RefundStatus.MANUAL_REQUIRED):
    """Refunds with a given status, oldest first: by default those the gateway cannot make, which
    staff make by hand. Paginated.
    """
    require_staff(request)
    return (
        Refund.objects.filter(status=status)
        .select_related("payment__booking", "payment__customer")
        .order_by("created_at")
    )


@router.post("/refunds/{refund_id}/done", response=StaffRefundOut, summary="Confirm a refund made by hand")
def refund_done(request: HttpRequest, refund_id: int, payload: NoteIn):
    """Record that a refund was made at the gateway or by bank transfer. The note keeps its
    reference.
    """
    staff = require_staff(request)
    refund = Refund.objects.filter(pk=refund_id).first()
    if refund is None:
        raise NotFound("Unknown refund.")
    refund = payments.mark_refund_done(refund, payload.note)
    record(staff, "refund.done", refund.payment.booking.reference, payload.note)
    return refund


# --- Reviews ---------------------------------------------------------------------------------


def _reviews() -> QuerySet[Review]:
    return Review.objects.select_related("booking", "provider", "customer")


@router.get("/reviews", response=list[ReviewOut], summary="Every review")
@paginate(PageNumberPagination, page_size=50)
def list_reviews(request: HttpRequest, filters: Query[ReviewFilters]):
    """Reviews, latest first, hidden ones included. ``q`` looks in the texts and names. Paginated."""
    require_staff(request)
    found = _reviews()
    if term := filters.q.strip():
        found = found.filter(
            Q(comment__icontains=term)
            | Q(provider_reply__icontains=term)
            | Q(customer__full_name__icontains=term)
            | Q(provider__display_name__icontains=term)
        )
    if filters.max_rating is not None:
        found = found.filter(rating__lte=filters.max_rating)
    if filters.published is not None:
        found = found.filter(is_published=filters.published)
    return found


@router.post("/reviews/{review_id}/publish", summary="Hide or show a review")
def publish_review(request: HttpRequest, review_id: int, published: bool):
    """Hide or show a review on the professional's profile."""
    staff = require_staff(request)
    review = _reviews().filter(pk=review_id).first()
    if review is None:
        raise NotFound("Unknown review.")
    set_review_published(review, published)
    record(
        staff,
        "review.show" if published else "review.hide",
        f"{review.customer.full_name}, {review.provider.display_name}",
    )
    return {"ok": True}
