"""Professional profiles: slugs, bank details, approval and weekly hours."""

from __future__ import annotations

from itertools import pairwise
from typing import TYPE_CHECKING

from django.db import transaction
from django.utils import timezone
from django.utils.text import slugify

from maalem.core.errors import ApiError, InvalidTransition
from maalem.core.references import random_code
from maalem.notifications.services import notify

from .models import AvailabilityRule, ProviderProfile, ProviderStatus

if TYPE_CHECKING:
    from datetime import time

    from maalem.accounts.models import User


def unique_slug(display_name: str) -> str:
    """Build a URL slug from a display name that no other professional uses yet."""
    base = slugify(display_name)[:60].strip("-") or "pro"
    slug = base
    while ProviderProfile.objects.filter(slug=slug).exists():
        slug = f"{base}-{random_code(4).lower()}"
    return slug


def validate_rib(rib: str) -> str:
    """Return a Moroccan RIB without spaces. Raises ApiError unless it has exactly 24 digits."""
    digits = rib.replace(" ", "")
    if len(digits) != 24 or not digits.isdigit():
        raise ApiError("invalid_rib", "A Moroccan RIB has exactly 24 digits.")
    return digits


def approve_provider(profile: ProviderProfile, staff: User | None = None) -> ProviderProfile:
    """Approve a professional's profile so customers can find and book them, and notify them."""
    if profile.status == ProviderStatus.APPROVED:
        return profile
    profile.status = ProviderStatus.APPROVED
    profile.approved_at = timezone.now()
    profile.save(update_fields=["status", "approved_at", "updated_at"])
    notify(profile.user, "provider_approved", data={"path": "/pro"})
    return profile


def refuse_provider(profile: ProviderProfile, status: str, note: str = "") -> ProviderProfile:
    """Reject or suspend a professional's profile and tell them why. Customers no longer find it."""
    if profile.status == status:
        return profile
    profile.status = status
    profile.save(update_fields=["status", "updated_at"])
    notify(profile.user, f"provider_{status}", data={"path": "/pro/profile"}, note=note)
    return profile


def resubmit_profile(profile: ProviderProfile) -> ProviderProfile:
    """Send a rejected profile back to staff, once its professional has corrected it."""
    if profile.status != ProviderStatus.REJECTED:
        raise InvalidTransition()
    profile.status = ProviderStatus.PENDING
    profile.save(update_fields=["status", "updated_at"])
    return profile


def replace_availability(profile: ProviderProfile, rules: list[tuple[int, time, time]]) -> None:
    """Replace a professional's weekly hours with ``rules`` (weekday 0 to 6, start, end). Raises
    ApiError on invalid or overlapping periods.
    """
    by_day: dict[int, list[tuple[time, time]]] = {}
    for weekday, start, end in rules:
        if not 0 <= weekday <= 6 or start >= end:
            raise ApiError("invalid_availability", "Each period needs a weekday 0-6 and start < end.")
        by_day.setdefault(weekday, []).append((start, end))
    for periods in by_day.values():
        periods.sort()
        for (_, previous_end), (next_start, _) in pairwise(periods):
            if next_start < previous_end:
                raise ApiError("invalid_availability", "Working periods of a day must not overlap.")
    with transaction.atomic():
        profile.availability_rules.all().delete()
        AvailabilityRule.objects.bulk_create(
            AvailabilityRule(provider=profile, weekday=w, start_time=s, end_time=e) for w, s, e in rules
        )
