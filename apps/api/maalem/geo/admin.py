"""Django admin pages for cities and districts."""

from django.contrib import admin

from .models import City, District


class DistrictInline(admin.TabularInline):
    model = District
    extra = 0


@admin.register(City)
class CityAdmin(admin.ModelAdmin):
    list_display = ("name_fr", "name_ar", "slug", "is_active", "sort_order")
    list_editable = ("is_active", "sort_order")
    inlines = [DistrictInline]
