"""Django admin pages for reviews."""

from django.contrib import admin

from .models import Review
from .services import refresh_provider_rating


@admin.register(Review)
class ReviewAdmin(admin.ModelAdmin):
    list_display = ("booking", "provider", "rating", "is_published", "created_at")
    list_filter = ("is_published", "rating")
    search_fields = ("booking__reference", "provider__display_name", "comment")
    readonly_fields = ("booking", "customer", "provider", "rating", "comment", "provider_reply", "replied_at")

    def save_model(self, request, obj, form, change):
        super().save_model(request, obj, form, change)
        refresh_provider_rating(obj.provider_id)
