"""Time-slot computation.

Working hours are weekly rules in the provider's city timezone (Africa/Casablanca
for Moroccan cities, which follows Morocco's Ramadan clock changes through ``zoneinfo``).
A slot is free when it lies inside a working-hours window, respects the minimum
booking lead time and overlaps neither a time-off period nor a booking that holds
the provider's time.
"""

from __future__ import annotations

from collections import defaultdict
from datetime import date, datetime, time, timedelta
from zoneinfo import ZoneInfo

from django.conf import settings
from django.utils import timezone

from .models import ProviderProfile

Interval = tuple[datetime, datetime]


def provider_timezone(provider: ProviderProfile) -> ZoneInfo:
    """Time zone of the professional's city."""
    return ZoneInfo(provider.city.timezone)


def _busy_intervals(provider: ProviderProfile, start: datetime, end: datetime) -> list[Interval]:
    from maalem.bookings.models import SLOT_HOLDING_STATUSES

    bookings = provider.bookings.filter(
        status__in=SLOT_HOLDING_STATUSES, scheduled_start__lt=end, scheduled_end__gt=start
    ).values_list("scheduled_start", "scheduled_end")
    time_off = provider.time_off.filter(starts_at__lt=end, ends_at__gt=start).values_list(
        "starts_at", "ends_at"
    )
    return [*bookings, *time_off]


def _overlaps(start: datetime, end: datetime, busy: list[Interval]) -> bool:
    return any(start < b_end and b_start < end for b_start, b_end in busy)


def _windows(provider: ProviderProfile) -> dict[int, list[tuple[time, time]]]:
    windows: dict[int, list[tuple[time, time]]] = defaultdict(list)
    for rule in provider.availability_rules.all():
        windows[rule.weekday].append((rule.start_time, rule.end_time))
    return windows


def earliest_start(now: datetime | None = None) -> datetime:
    """Earliest time a new booking can start, BOOKING_MIN_LEAD_MINUTES from now."""
    return (now or timezone.now()) + timedelta(minutes=settings.BOOKING_MIN_LEAD_MINUTES)


def available_slots(
    provider: ProviderProfile,
    start_date: date,
    days: int,
    duration_minutes: int,
    now: datetime | None = None,
) -> list[tuple[date, list[datetime]]]:
    """Free start times for a job of ``duration_minutes``, day by day over ``days`` days from
    ``start_date``, within the professional's hours and outside their bookings and time off.
    """
    tz = provider_timezone(provider)
    duration = timedelta(minutes=duration_minutes)
    step = timedelta(minutes=settings.SLOT_STEP_MINUTES)
    earliest = earliest_start(now)
    latest = (now or timezone.now()) + timedelta(days=settings.BOOKING_MAX_ADVANCE_DAYS)
    range_start = datetime.combine(start_date, time.min, tzinfo=tz)
    busy = _busy_intervals(provider, range_start, range_start + timedelta(days=days + 1))
    windows = _windows(provider)

    result: list[tuple[date, list[datetime]]] = []
    for offset in range(days):
        day = start_date + timedelta(days=offset)
        slots: list[datetime] = []
        for window_start, window_end in sorted(windows.get(day.weekday(), [])):
            cursor = datetime.combine(day, window_start, tzinfo=tz)
            limit = datetime.combine(day, window_end, tzinfo=tz)
            while cursor + duration <= limit:
                if earliest <= cursor <= latest and not _overlaps(cursor, cursor + duration, busy):
                    slots.append(cursor)
                cursor += step
        result.append((day, slots))
    return result


def is_slot_available(
    provider: ProviderProfile, start: datetime, end: datetime, now: datetime | None = None
) -> bool:
    """Whether a professional can take a job from ``start`` to ``end``: inside the booking window,
    on one day, within their hours, and clear of their bookings and time off.
    """
    if start < earliest_start(now):
        return False
    if start > (now or timezone.now()) + timedelta(days=settings.BOOKING_MAX_ADVANCE_DAYS):
        return False
    tz = provider_timezone(provider)
    local_start, local_end = start.astimezone(tz), end.astimezone(tz)
    if local_start.date() != local_end.date():
        return False
    inside_window = any(
        window_start <= local_start.time() and local_end.time() <= window_end
        for window_start, window_end in _windows(provider).get(local_start.weekday(), [])
    )
    return inside_window and not _overlaps(start, end, _busy_intervals(provider, start, end))
