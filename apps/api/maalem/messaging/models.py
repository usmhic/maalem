"""Conversations between customers and professionals."""

from django.conf import settings
from django.db import models

from maalem.core.models import TimeStampedModel


class Conversation(TimeStampedModel):
    """The thread between one customer and one professional, with each side's last read time."""

    customer = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="conversations"
    )
    provider = models.ForeignKey(
        "providers.ProviderProfile", on_delete=models.CASCADE, related_name="conversations"
    )
    last_message_at = models.DateTimeField(null=True, blank=True, db_index=True)
    customer_last_read_at = models.DateTimeField(null=True, blank=True)
    provider_last_read_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["-last_message_at", "-created_at"]
        constraints = [
            models.UniqueConstraint(fields=["customer", "provider"], name="unique_conversation_pair")
        ]


class Message(models.Model):
    """A message in a conversation."""

    conversation = models.ForeignKey(Conversation, on_delete=models.CASCADE, related_name="messages")
    sender = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    body = models.TextField(max_length=2000)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        ordering = ["created_at", "id"]
