"""Django admin pages for professionals."""

from django.contrib import admin

from .models import AvailabilityRule, PortfolioImage, ProviderProfile, ProviderService, TimeOff
from .services import approve_provider


class ServiceInline(admin.TabularInline):
    model = ProviderService
    extra = 0


class AvailabilityInline(admin.TabularInline):
    model = AvailabilityRule
    extra = 0


class PortfolioInline(admin.TabularInline):
    model = PortfolioImage
    extra = 0


@admin.register(ProviderProfile)
class ProviderProfileAdmin(admin.ModelAdmin):
    list_display = (
        "display_name",
        "city",
        "status",
        "is_verified",
        "rating_avg",
        "rating_count",
        "completed_jobs",
        "created_at",
    )
    list_filter = ("status", "is_verified", "city", "categories")
    search_fields = ("display_name", "slug", "user__email", "user__phone")
    raw_id_fields = ("user",)
    filter_horizontal = ("categories", "districts")
    readonly_fields = ("rating_avg", "rating_count", "completed_jobs", "approved_at")
    inlines = [ServiceInline, AvailabilityInline, PortfolioInline]
    actions = ["approve"]

    @admin.action(description="Approve selected professionals")
    def approve(self, request, queryset):
        for profile in queryset:
            approve_provider(profile, request.user)


admin.site.register(TimeOff)
