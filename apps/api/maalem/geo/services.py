"""Cities and districts: opening a city to users needs somewhere to work in it."""

from __future__ import annotations

from typing import Any

from maalem.core.errors import ApiError
from maalem.core.slugs import slug_for

from .models import City, District


def save_city(city: City, data: dict[str, Any]) -> City:
    """Create or change a city. Opening one that has no active district is refused: every booking
    takes place in a district.
    """
    for field, value in data.items():
        setattr(city, field, value)
    if city.is_active and not (city.pk and city.districts.filter(is_active=True).exists()):
        raise ApiError("city_without_district", "Add a district before opening the city.")
    city.slug = city.slug or slug_for(city.name_fr, City.objects.all())
    city.save()
    return city


def save_district(district: District, data: dict[str, Any]) -> District:
    """Create or change a district. The last active district of an open city stays."""
    for field, value in data.items():
        setattr(district, field, value)
    others = district.city.districts.filter(is_active=True).exclude(pk=district.pk)
    if district.city.is_active and not district.is_active and not others.exists():
        raise ApiError("city_without_district", "An open city needs at least one district.")
    district.slug = district.slug or slug_for(district.name_fr, district.city.districts.all())
    district.save()
    return district
