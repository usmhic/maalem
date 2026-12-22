"""Django admin pages for bookings."""

from django.contrib import admin

from .models import Booking, BookingEvent, Quote


class EventInline(admin.TabularInline):
    model = BookingEvent
    extra = 0
    can_delete = False
    readonly_fields = ("actor", "from_status", "to_status", "note", "created_at")

    def has_add_permission(self, request, obj=None):
        return False


@admin.register(Booking)
class BookingAdmin(admin.ModelAdmin):
    list_display = (
        "reference",
        "kind",
        "status",
        "title",
        "customer",
        "provider",
        "scheduled_start",
        "base_amount",
    )
    list_filter = ("status", "kind", "category")
    search_fields = ("reference", "customer__email", "provider__display_name")
    raw_id_fields = ("customer", "provider", "service", "consultation", "cancelled_by")
    date_hierarchy = "scheduled_start"
    inlines = [EventInline]

    def get_readonly_fields(self, request, obj=None):
        # State changes go through the workflow (API) so that money and notifications stay consistent.
        return [f.name for f in self.model._meta.fields] if obj else []


@admin.register(Quote)
class QuoteAdmin(admin.ModelAdmin):
    list_display = ("consultation", "title", "amount", "status", "valid_until")
    raw_id_fields = ("consultation", "service", "booking")
