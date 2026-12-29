"""Service categories."""

from __future__ import annotations

from typing import Any

from maalem.core.slugs import slug_for

from .models import ServiceCategory


def save_category(category: ServiceCategory, data: dict[str, Any]) -> ServiceCategory:
    """Create or change a category. A closed one is no longer offered, and its bookings stay."""
    for field, value in data.items():
        setattr(category, field, value)
    category.slug = category.slug or slug_for(category.name_fr, ServiceCategory.objects.all())
    category.save()
    return category
