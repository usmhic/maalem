"""Django admin pages for payments, earnings and payouts."""

from django.contrib import admin

from .models import Earning, FeePolicy, Payment, Payout, Refund


@admin.register(FeePolicy)
class FeePolicyAdmin(admin.ModelAdmin):
    list_display = (
        "name",
        "is_active",
        "city",
        "category",
        "booking_kind",
        "customer_fee_percent",
        "customer_fee_fixed",
        "provider_commission_percent",
        "priority",
        "valid_from",
        "valid_until",
    )
    list_filter = ("is_active", "booking_kind", "city", "category")
    fieldsets = (
        (None, {"fields": ("name", "is_active", "priority", "valid_from", "valid_until")}),
        ("Applies to (empty = all)", {"fields": ("city", "category", "booking_kind")}),
        (
            "Customer service fee",
            {
                "fields": (
                    "customer_fee_percent",
                    "customer_fee_fixed",
                    "customer_fee_min",
                    "customer_fee_max",
                )
            },
        ),
        ("Professional commission", {"fields": ("provider_commission_percent", "provider_commission_fixed")}),
        (
            "Cancellations and disputes",
            {
                "fields": (
                    "free_cancellation_hours",
                    "late_cancellation_provider_percent",
                    "dispute_window_hours",
                )
            },
        ),
    )


class ReadOnlyAdmin(admin.ModelAdmin):
    """Money records are changed only through the payment workflows."""

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(Payment)
class PaymentAdmin(ReadOnlyAdmin):
    list_display = (
        "reference",
        "booking",
        "gateway",
        "status",
        "total_amount",
        "customer_fee",
        "provider_commission",
        "refunded_amount",
        "paid_at",
    )
    list_filter = ("status", "gateway")
    search_fields = ("reference", "booking__reference", "gateway_transaction_id")


@admin.register(Refund)
class RefundAdmin(ReadOnlyAdmin):
    list_display = ("payment", "amount", "status", "reason", "created_at")
    list_filter = ("status",)


@admin.register(Earning)
class EarningAdmin(ReadOnlyAdmin):
    list_display = ("booking", "provider", "amount", "status", "available_at", "payout")
    list_filter = ("status",)


@admin.register(Payout)
class PayoutAdmin(ReadOnlyAdmin):
    list_display = ("reference", "provider", "amount", "status", "created_at", "processed_at")
    list_filter = ("status",)
