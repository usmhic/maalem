"""Reviews: writing them as a customer, reading and answering them as a professional."""

from datetime import datetime

from django.http import HttpRequest
from ninja import Field, Router, Schema, Status
from ninja.pagination import PageNumberPagination, paginate

from maalem.bookings.api import get_booking_for
from maalem.core.auth import current_user, jwt_auth, require_provider
from maalem.core.errors import NotFound

from . import services
from .models import Review

router = Router(tags=["reviews"], auth=jwt_auth)


class ReviewIn(Schema):
    rating: int = Field(ge=1, le=5)
    comment: str = Field("", max_length=2000)


class ReplyIn(Schema):
    reply: str = Field(min_length=1, max_length=2000)


class ReviewOut(Schema):
    id: int
    booking_reference: str
    booking_title: str
    provider_name: str
    provider_slug: str
    customer_name: str
    rating: int
    comment: str
    provider_reply: str
    replied_at: datetime | None
    is_published: bool
    created_at: datetime

    @staticmethod
    def resolve_booking_reference(obj: Review) -> str:
        return obj.booking.reference

    @staticmethod
    def resolve_booking_title(obj: Review) -> str:
        return obj.booking.title

    @staticmethod
    def resolve_provider_name(obj: Review) -> str:
        return obj.provider.display_name

    @staticmethod
    def resolve_provider_slug(obj: Review) -> str:
        return obj.provider.slug

    @staticmethod
    def resolve_customer_name(obj: Review) -> str:
        return obj.customer.full_name


def _reviews():
    return Review.objects.select_related("booking", "provider", "customer")


@router.post("/bookings/{reference}/review", response={201: ReviewOut}, summary="Review a completed booking")
def create_review(request: HttpRequest, reference: str, payload: ReviewIn):
    """Review a completed booking as its customer, once."""
    user = current_user(request)
    review = services.create_review(get_booking_for(user, reference), user, payload.rating, payload.comment)
    return Status(201, _reviews().get(pk=review.pk))


@router.get("/me/reviews", response=list[ReviewOut], summary="Reviews I wrote")
@paginate(PageNumberPagination, page_size=20)
def my_reviews(request: HttpRequest):
    """Reviews the signed-in customer wrote. Paginated."""
    return _reviews().filter(customer=current_user(request))


@router.get("/pro/reviews", response=list[ReviewOut], summary="Reviews I received")
@paginate(PageNumberPagination, page_size=20)
def received_reviews(request: HttpRequest):
    """Reviews the signed-in professional received. Paginated."""
    return _reviews().filter(provider=require_provider(request))


@router.post("/pro/reviews/{review_id}/reply", response=ReviewOut, summary="Reply publicly to a review")
def reply(request: HttpRequest, review_id: int, payload: ReplyIn):
    """Publish or replace the professional's public reply to a review of them."""
    review = _reviews().filter(pk=review_id, provider=require_provider(request)).first()
    if review is None:
        raise NotFound("Unknown review.")
    return services.reply_to_review(review, current_user(request), payload.reply)
