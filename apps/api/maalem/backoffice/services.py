"""The log of staff actions, and the figures of the overview."""

from __future__ import annotations

from datetime import date, datetime, time, timedelta
from typing import TYPE_CHECKING, Any
from zoneinfo import ZoneInfo

from django.conf import settings
from django.db.models import Count, QuerySet, Sum
from django.db.models.functions import TruncDate
from django.utils import timezone

from maalem.accounts.models import DELETED_EMAIL_DOMAIN, User
from maalem.bookings.models import Booking
from maalem.payments.models import Payment, PaymentStatus

from .models import StaffAction

if TYPE_CHECKING:
    from django.db.models import Model


def record(actor: User, action: str, target: str, note: str = "") -> StaffAction:
    """Write down what a staff member just did."""
    return StaffAction.objects.create(actor=actor, action=action, target=target[:160], note=note[:255])


def accounts() -> QuerySet[User]:
    """Every account that was not deleted by its owner."""
    return User.objects.exclude(email__endswith=f"@{DELETED_EMAIL_DOMAIN}")


def received_payments() -> QuerySet[Payment]:
    """Payments whose money, or part of it, the platform kept."""
    return Payment.objects.filter(status__in=[PaymentStatus.SUCCEEDED, PaymentStatus.PARTIALLY_REFUNDED])


def daily_figures(days: int) -> list[dict[str, Any]]:
    """One line per day, today last, in the platform's time zone: bookings asked for, money paid by
    customers, the platform's share of it, and new accounts.
    """
    zone = ZoneInfo(settings.TIME_ZONE)
    today = timezone.localdate(timezone=zone)
    first = today - timedelta(days=days - 1)
    since = datetime.combine(first, time(), tzinfo=zone)

    def per_day[M: Model](qs: QuerySet[M], field: str, **figures: Any) -> dict[date, dict[str, Any]]:
        rows = (
            qs.filter(**{f"{field}__gte": since})
            .order_by()
            .annotate(day=TruncDate(field, tzinfo=zone))
            .values("day")
            .annotate(**figures)
        )
        return {row["day"]: row for row in rows}

    bookings = per_day(Booking.objects.all(), "created_at", n=Count("pk"))
    people = per_day(accounts(), "date_joined", n=Count("pk"))
    money = per_day(
        received_payments(),
        "paid_at",
        paid=Sum("total_amount"),
        fee=Sum("customer_fee"),
        commission=Sum("provider_commission"),
    )
    figures = []
    for offset in range(days):
        day = first + timedelta(days=offset)
        paid = money.get(day, {})
        figures.append(
            {
                "day": day,
                "bookings": bookings.get(day, {}).get("n", 0),
                "accounts": people.get(day, {}).get("n", 0),
                "gross_volume": paid.get("paid") or 0,
                "platform_revenue": (paid.get("fee") or 0) + (paid.get("commission") or 0),
            }
        )
    return figures
