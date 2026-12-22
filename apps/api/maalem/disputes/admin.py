"""Django admin pages for disputes."""

from django.contrib import admin

from .models import Dispute, DisputeMessage


class MessageInline(admin.TabularInline):
    model = DisputeMessage
    extra = 0
    readonly_fields = ("author", "body", "from_staff", "created_at")


@admin.register(Dispute)
class DisputeAdmin(admin.ModelAdmin):
    list_display = ("booking", "reason", "status", "resolution", "refund_amount", "created_at")
    list_filter = ("status", "reason", "resolution")
    search_fields = ("booking__reference",)
    inlines = [MessageInline]
    readonly_fields = [f.name for f in Dispute._meta.fields]
