"""Push notification delivery.

The default backend only logs. A production backend (for example one speaking
UnifiedPush, Firebase Cloud Messaging or APNs) implements ``send`` and is
selected with the ``PUSH_BACKEND`` setting (dotted path).
"""

import logging
from functools import cache
from typing import Protocol

from django.conf import settings
from django.utils.module_loading import import_string

logger = logging.getLogger(__name__)


class PushBackend(Protocol):
    """Sends a notification to one device."""

    def send(self, device, notification) -> None: ...


class LoggingPushBackend:
    """Default push backend: logs notifications instead of sending them."""

    def send(self, device, notification) -> None:
        logger.info("push[%s] -> user %s: %s", device.platform, device.user_id, notification.title)


@cache
def push_backend() -> PushBackend:
    """The push backend set by PUSH_BACKEND."""
    path = getattr(settings, "PUSH_BACKEND", "maalem.notifications.push.LoggingPushBackend")
    return import_string(path)()  # type: ignore[no-any-return]
