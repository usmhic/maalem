"""Customer reviews of completed bookings and professionals' replies."""

from __future__ import annotations

from decimal import ROUND_HALF_UP, Decimal
from typing import TYPE_CHECKING

from django.db import IntegrityError, transaction
from django.db.models import Avg, Count
from django.utils import timezone

from maalem.bookings.models import Booking, BookingStatus
from maalem.core.errors import ApiError, Forbidden
from maalem.notifications.services import notify
from maalem.providers.models import ProviderProfile

from .models import Review

if TYPE_CHECKING:
    from maalem.accounts.models import User


def refresh_provider_rating(provider_id: int) -> None:
    """Recompute a professional's average rating and review count from their published reviews."""
    stats = Review.objects.filter(provider_id=provider_id, is_published=True).aggregate(
        avg=Avg("rating"), count=Count("id")
    )
    average = Decimal(stats["avg"] or 0).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    ProviderProfile.objects.filter(pk=provider_id).update(rating_avg=average, rating_count=stats["count"])


def create_review(booking: Booking, user: User, rating: int, comment: str = "") -> Review:
    """Review a completed booking as its customer, once per booking, and update the professional's
    rating.
    """
    if booking.customer_id != user.pk:
        raise Forbidden()
    if booking.status != BookingStatus.COMPLETED:
        raise ApiError("review_not_allowed", "You can review a booking once it is completed.")
    try:
        with transaction.atomic():
            review = Review.objects.create(
                booking=booking,
                customer=user,
                provider=booking.provider,
                rating=rating,
                comment=comment,
            )
            refresh_provider_rating(booking.provider_id)
            notify(
                booking.provider.user,
                "review_received",
                data={"path": "/pro/reviews"},
                customer=user.full_name,
                rating=rating,
            )
    except IntegrityError as exc:
        raise ApiError("already_reviewed", "You already reviewed this booking.", status=409) from exc
    return review


def set_review_published(review: Review, published: bool) -> Review:
    """Hide an abusive review, or show it again, and update the professional's rating."""
    with transaction.atomic():
        review.is_published = published
        review.save(update_fields=["is_published", "updated_at"])
        refresh_provider_rating(review.provider_id)
    return review


def reply_to_review(review: Review, user: User, reply: str) -> Review:
    """Publish or replace the professional's reply to a review of them."""
    if review.provider.user_id != user.pk:
        raise Forbidden()
    review.provider_reply = reply
    review.replied_at = timezone.now()
    review.save(update_fields=["provider_reply", "replied_at", "updated_at"])
    return review
