"""Django admin pages for messages."""

from django.contrib import admin

from .models import Conversation


@admin.register(Conversation)
class ConversationAdmin(admin.ModelAdmin):
    # Message contents are private and deliberately not exposed in the admin.
    list_display = ("customer", "provider", "last_message_at", "created_at")
    raw_id_fields = ("customer", "provider")
