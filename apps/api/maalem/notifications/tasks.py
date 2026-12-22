"""Background tasks of notifications."""

import logging

from django.conf import settings
from django.core.mail import send_mail
from django.tasks import task

logger = logging.getLogger(__name__)


@task
def deliver_notification(notification_id: int, send_email: bool) -> None:
    """Send a notification by email (when asked) and to the user's registered devices."""
    from .models import Notification
    from .push import push_backend

    notification = Notification.objects.select_related("user").filter(pk=notification_id).first()
    if notification is None:
        return
    user = notification.user
    if send_email:
        link = notification.data.get("path", "")
        body = notification.body
        if link:
            body += f"\n\n{settings.PUBLIC_WEB_URL}{link}"
        send_mail(
            subject=f"Maalem · {notification.title}",
            message=body,
            from_email=settings.DEFAULT_FROM_EMAIL,
            recipient_list=[user.email],
            fail_silently=False,
        )
    for device in user.devices.all():
        push_backend().send(device, notification)
