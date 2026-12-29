"""Creating notifications from templates in French, Arabic, English and Spanish, and delivering them in the
background.
"""

from __future__ import annotations

import logging
from datetime import datetime
from typing import Any
from zoneinfo import ZoneInfo

from django.conf import settings
from django.db import transaction

from maalem.core.i18n import normalize_language
from maalem.core.money import format_mad

from .models import Notification
from .tasks import deliver_notification
from .templates import EMAIL_KINDS, TEMPLATES

logger = logging.getLogger(__name__)


def format_datetime(value: datetime) -> str:
    """Format a date and time in the platform's time zone, as ``dd/mm/yyyy HH:MM``."""
    local = value.astimezone(ZoneInfo(settings.TIME_ZONE))
    return local.strftime("%d/%m/%Y %H:%M")


def render(kind: str, language: str, context: dict[str, Any]) -> tuple[str, str]:
    """Render the title and body of a notification of ``kind`` in ``language``, formatting amounts
    and dates in ``context``.
    """
    lang = normalize_language(language)
    title, body = TEMPLATES[kind][lang]
    values = {
        key: (
            format_mad(value)
            if key == "amount"
            else format_datetime(value)
            if isinstance(value, datetime)
            else value
        )
        for key, value in context.items()
    }
    for key, value in list(values.items()):
        if isinstance(value, dict) and lang in value:
            values[key] = value[lang]
    # Some texts end with an optional note.
    return title.format(**values), body.format(**values).strip()


def notify(user, kind: str, data: dict[str, Any] | None = None, **context: Any) -> Notification:
    """Create an in-app notification in the user's language and schedule delivery
    on other channels (email, push) once the surrounding transaction commits."""
    title, body = render(kind, user.preferred_language, context)
    notification = Notification.objects.create(
        user=user, kind=kind, title=title[:160], body=body[:500], data=data or {}
    )
    send_email = kind in EMAIL_KINDS and bool(user.email)
    transaction.on_commit(lambda: _enqueue(notification.pk, send_email))
    return notification


def _enqueue(notification_id: int, send_email: bool) -> None:
    try:
        deliver_notification.enqueue(notification_id, send_email)
    except Exception:  # delivery must never break the business transaction
        logger.exception("Could not enqueue notification %s", notification_id)
