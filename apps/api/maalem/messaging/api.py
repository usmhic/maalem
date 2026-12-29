"""Messages between customers and professionals (``/conversations``)."""

from datetime import datetime
from typing import Literal

from django.http import HttpRequest
from ninja import Field, Query, Router, Schema, Status

from maalem.core.auth import current_user, jwt_auth
from maalem.core.errors import NotFound
from maalem.core.media import absolute_media_url
from maalem.core.schemas import OkOut
from maalem.core.throttling import AccountLimit
from maalem.providers.api import get_public_provider

from . import services
from .models import Conversation

router = Router(tags=["messages"], auth=jwt_auth)


class ConversationOut(Schema):
    id: int
    viewer_role: str
    counterpart_name: str
    counterpart_avatar_url: str | None
    provider_slug: str
    last_message: str | None
    last_message_at: datetime | None
    unread_count: int


class MessageOut(Schema):
    id: int
    body: str
    mine: bool
    created_at: datetime


class StartIn(Schema):
    provider: str = Field(description="Professional slug")
    body: str = Field(min_length=1, max_length=2000)


class MessageIn(Schema):
    body: str = Field(min_length=1, max_length=2000)


class MessagesQuery(Schema):
    before: int | None = Field(None, description="Return messages older than this message id")
    limit: int = Field(50, ge=1, le=100)


def _conversation_dict(conversation: Conversation, user) -> dict[str, object]:
    is_customer = conversation.customer_id == user.pk
    last = conversation.messages.order_by("-created_at", "-id").first()
    return {
        "id": conversation.pk,
        "viewer_role": "customer" if is_customer else "provider",
        "counterpart_name": (
            conversation.provider.display_name if is_customer else conversation.customer.full_name
        ),
        "counterpart_avatar_url": absolute_media_url(conversation.provider.avatar) if is_customer else None,
        "provider_slug": conversation.provider.slug,
        "last_message": last.body[:120] if last else None,
        "last_message_at": conversation.last_message_at,
        "unread_count": getattr(conversation, "unread_count", 0),
    }


def _get(request: HttpRequest, conversation_id: int) -> Conversation:
    user = current_user(request)
    conversation = services.conversations_for(user).filter(pk=conversation_id).first()
    if conversation is None:
        raise NotFound("Unknown conversation.")
    return conversation


@router.get("", response=list[ConversationOut], summary="My conversations")
def list_conversations(request: HttpRequest):
    """The signed-in user's conversations, most recent first, with their unread counts."""
    user = current_user(request)
    return [_conversation_dict(c, user) for c in services.conversations_for(user)[:100]]


@router.get("/unread-count", response=dict[str, int], summary="Unread messages")
def unread(request: HttpRequest, role: Literal["customer", "provider"] | None = None):
    """Number of unread messages across all conversations, or only those where the user is the
    customer or the professional (``role``).
    """
    return {"unread": services.unread_total(current_user(request), role)}


@router.post(
    "",
    response={201: ConversationOut},
    summary="Message a professional",
    throttle=[AccountLimit("conversation", "30/h")],
)
def start(request: HttpRequest, payload: StartIn):
    """Send a first message to a professional, opening the conversation or reusing the existing one."""
    user = current_user(request)
    conversation = services.get_or_create_conversation(user, get_public_provider(payload.provider))
    services.send_message(conversation, user, payload.body)
    return Status(201, _conversation_dict(_get(request, conversation.pk), user))


@router.get("/{conversation_id}", response=ConversationOut, summary="Conversation")
def get_conversation(request: HttpRequest, conversation_id: int):
    """A conversation the signed-in user takes part in."""
    return _conversation_dict(_get(request, conversation_id), current_user(request))


@router.get("/{conversation_id}/messages", response=list[MessageOut], summary="Messages, newest last")
def list_messages(request: HttpRequest, conversation_id: int, query: Query[MessagesQuery]):
    """Messages of a conversation, oldest first. Pass ``before`` to load older ones."""
    user = current_user(request)
    conversation = _get(request, conversation_id)
    qs = conversation.messages.order_by("-created_at", "-id")
    if query.before:
        qs = qs.filter(id__lt=query.before)
    messages = list(qs[: query.limit])
    messages.reverse()
    return [
        {"id": m.pk, "body": m.body, "mine": m.sender_id == user.pk, "created_at": m.created_at}
        for m in messages
    ]


@router.post(
    "/{conversation_id}/messages",
    response={201: MessageOut},
    summary="Send a message",
    throttle=[AccountLimit("message", "120/h")],
)
def send(request: HttpRequest, conversation_id: int, payload: MessageIn):
    """Send a message in a conversation."""
    user = current_user(request)
    message = services.send_message(_get(request, conversation_id), user, payload.body)
    return Status(
        201, {"id": message.pk, "body": message.body, "mine": True, "created_at": message.created_at}
    )


@router.post("/{conversation_id}/read", response=OkOut, summary="Mark as read")
def mark_read(request: HttpRequest, conversation_id: int):
    """Mark a conversation as read."""
    services.mark_read(_get(request, conversation_id), current_user(request))
    return {"ok": True}
