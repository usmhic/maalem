"""Conversations between a customer and a professional, and their messages."""

from __future__ import annotations

from typing import TYPE_CHECKING

from django.db import transaction
from django.db.models import Count, F, Q, QuerySet
from django.utils import timezone

from maalem.core.errors import ApiError, Forbidden
from maalem.notifications.services import notify

from .models import Conversation, Message

if TYPE_CHECKING:
    from maalem.accounts.models import User
    from maalem.providers.models import ProviderProfile


def get_or_create_conversation(customer: User, provider: ProviderProfile) -> Conversation:
    """Return the conversation between a customer and a professional, creating it if needed."""
    if provider.user_id == customer.pk:
        raise ApiError("cannot_message_yourself", "You cannot message yourself.")
    conversation, _ = Conversation.objects.get_or_create(customer=customer, provider=provider)
    return conversation


def conversations_for(user: User, role: str | None = None) -> QuerySet[Conversation]:
    """Conversations of a user with the number of unread messages annotated. A professional who also
    books others has two sides: ``role`` (``customer`` or ``provider``) keeps one of them.
    """
    sides = {"customer": Q(customer=user), "provider": Q(provider__user=user)}
    return (
        Conversation.objects.filter(sides[role] if role else sides["customer"] | sides["provider"])
        .select_related("customer", "provider__user")
        .annotate(
            unread_count=Count(
                "messages",
                filter=~Q(messages__sender=user)
                & (
                    Q(customer=user, customer_last_read_at__isnull=True)
                    | Q(customer=user, messages__created_at__gt=F("customer_last_read_at"))
                    | Q(provider__user=user, provider_last_read_at__isnull=True)
                    | Q(provider__user=user, messages__created_at__gt=F("provider_last_read_at"))
                ),
            )
        )
    )


def unread_total(user: User, role: str | None = None) -> int:
    """Number of unread messages across a user's conversations, on one side or both."""
    return sum(getattr(c, "unread_count", 0) for c in conversations_for(user, role))


def require_participant(conversation: Conversation, user: User) -> None:
    """Raise Forbidden unless ``user`` is the conversation's customer or professional."""
    if user.pk not in (conversation.customer_id, conversation.provider.user_id):
        raise Forbidden()


def send_message(conversation: Conversation, sender: User, body: str) -> Message:
    """Post a message in a conversation, mark it read for its sender and notify the other side."""
    require_participant(conversation, sender)
    with transaction.atomic():
        message = Message.objects.create(conversation=conversation, sender=sender, body=body)
        is_customer = sender.pk == conversation.customer_id
        read_field = "customer_last_read_at" if is_customer else "provider_last_read_at"
        Conversation.objects.filter(pk=conversation.pk).update(
            last_message_at=message.created_at, **{read_field: message.created_at}
        )
        recipient = conversation.provider.user if is_customer else conversation.customer
        sender_name = conversation.provider.display_name if not is_customer else sender.full_name
        notify(
            recipient,
            "message_received",
            data={"conversation": conversation.pk, "path": f"/messages/{conversation.pk}"},
            sender=sender_name,
            preview=body[:80],
        )
    return message


def mark_read(conversation: Conversation, user: User) -> None:
    """Mark a conversation as read up to now for ``user``."""
    require_participant(conversation, user)
    field = "customer_last_read_at" if user.pk == conversation.customer_id else "provider_last_read_at"
    Conversation.objects.filter(pk=conversation.pk).update(**{field: timezone.now()})
