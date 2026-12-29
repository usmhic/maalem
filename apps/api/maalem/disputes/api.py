"""Disputes on bookings, for their customer and professional."""

from datetime import datetime
from typing import Literal

from django.db.models import Q
from django.http import HttpRequest
from ninja import Field, Router, Schema, Status

from maalem.bookings.api import get_booking_for, viewer_role
from maalem.core.auth import current_user, jwt_auth
from maalem.core.errors import NotFound

from . import services
from .models import Dispute, DisputeReason

router = Router(tags=["disputes"], auth=jwt_auth)


class DisputeIn(Schema):
    reason: DisputeReason
    description: str = Field(min_length=20, max_length=3000)


class DisputeMessageIn(Schema):
    body: str = Field(min_length=1, max_length=2000)


class DisputeMessageOut(Schema):
    id: int
    author_name: str
    from_staff: bool
    mine: bool
    body: str
    created_at: datetime


class DisputeOut(Schema):
    id: int
    booking_reference: str
    booking_title: str
    viewer_role: Literal["customer", "provider", "staff"]
    opened_by_role: str
    reason: str
    description: str
    status: str
    resolution: str
    refund_amount: int
    resolution_note: str
    resolved_at: datetime | None
    created_at: datetime
    messages: list[DisputeMessageOut]


def dispute_dict(dispute: Dispute, user) -> dict[str, object]:
    """Serialize a dispute for ``user``, with its messages."""
    booking = dispute.booking
    return {
        "id": dispute.pk,
        "booking_reference": booking.reference,
        "booking_title": booking.title,
        "viewer_role": viewer_role(booking, user),
        "opened_by_role": "customer" if dispute.opened_by_id == booking.customer_id else "provider",
        "reason": dispute.reason,
        "description": dispute.description,
        "status": dispute.status,
        "resolution": dispute.resolution,
        "refund_amount": dispute.refund_amount,
        "resolution_note": dispute.resolution_note,
        "resolved_at": dispute.resolved_at,
        "created_at": dispute.created_at,
        "messages": [
            {
                "id": m.pk,
                "author_name": "Équipe Maalem" if m.from_staff else m.author.full_name,
                "from_staff": m.from_staff,
                "mine": m.author_id == user.pk,
                "body": m.body,
                "created_at": m.created_at,
            }
            for m in dispute.messages.select_related("author")
        ],
    }


def get_dispute_for(user, dispute_id: int) -> Dispute:
    """A dispute ``user`` can see. Raises NotFound otherwise."""
    dispute = (
        Dispute.objects.select_related("booking__provider__user", "booking__customer")
        .filter(pk=dispute_id)
        .first()
    )
    if dispute is None or not services.can_view(dispute, user):
        raise NotFound("Unknown dispute.")
    return dispute


@router.post("/bookings/{reference}/dispute", response={201: DisputeOut}, summary="Open a dispute")
def open_dispute(request: HttpRequest, reference: str, payload: DisputeIn):
    """Open a dispute on a booking, as its customer or professional. Staff then review it."""
    user = current_user(request)
    dispute = services.open_dispute(
        get_booking_for(user, reference), user, payload.reason, payload.description
    )
    return Status(201, dispute_dict(get_dispute_for(user, dispute.pk), user))


@router.get("/disputes", response=list[DisputeOut], summary="My disputes")
def list_disputes(request: HttpRequest):
    """Disputes on the signed-in user's bookings."""
    user = current_user(request)
    qs = Dispute.objects.select_related("booking").filter(
        Q(booking__customer=user) | Q(booking__provider__user=user)
    )
    return [dispute_dict(d, user) for d in qs[:100]]


@router.get("/disputes/{dispute_id}", response=DisputeOut, summary="Dispute details")
def get_dispute(request: HttpRequest, dispute_id: int):
    """A dispute on one of the signed-in user's bookings, with its messages."""
    user = current_user(request)
    return dispute_dict(get_dispute_for(user, dispute_id), user)


@router.post("/disputes/{dispute_id}/messages", response=DisputeOut, summary="Add a message or evidence")
def post_message(request: HttpRequest, dispute_id: int, payload: DisputeMessageIn):
    """Add a message or evidence to an open dispute."""
    user = current_user(request)
    dispute = get_dispute_for(user, dispute_id)
    services.add_message(dispute, user, payload.body)
    return dispute_dict(dispute, user)
