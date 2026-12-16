from datetime import datetime
from typing import Any, Literal

from django.http import HttpRequest
from django.utils import timezone
from ninja import Field, Router, Schema
from ninja.pagination import PageNumberPagination, paginate

from maalem.core.auth import current_user, jwt_auth
from maalem.core.schemas import OkOut

from .models import Device

router = Router(tags=["notifications"], auth=jwt_auth)


class NotificationOut(Schema):
    id: int
    kind: str
    title: str
    body: str
    data: dict[str, Any]
    read_at: datetime | None
    created_at: datetime


class DeviceIn(Schema):
    platform: Literal["android", "ios", "web"]
    token: str = Field(min_length=8, max_length=512)


class DeviceRemoveIn(Schema):
    token: str


@router.get("", response=list[NotificationOut], summary="My notifications, newest first")
@paginate(PageNumberPagination, page_size=30)
def list_notifications(request: HttpRequest, unread: bool = False):
    qs = current_user(request).notifications.all()
    return qs.filter(read_at__isnull=True) if unread else qs


@router.get("/unread-count", response=dict[str, int], summary="Unread notifications")
def unread_count(request: HttpRequest):
    return {"unread": current_user(request).notifications.filter(read_at__isnull=True).count()}


@router.post("/{notification_id}/read", response=OkOut, summary="Mark one as read")
def mark_read(request: HttpRequest, notification_id: int):
    current_user(request).notifications.filter(pk=notification_id, read_at__isnull=True).update(
        read_at=timezone.now()
    )
    return {"ok": True}


@router.post("/read-all", response=OkOut, summary="Mark all as read")
def mark_all_read(request: HttpRequest):
    current_user(request).notifications.filter(read_at__isnull=True).update(read_at=timezone.now())
    return {"ok": True}


@router.post("/devices", response=OkOut, summary="Register a push notification token")
def register_device(request: HttpRequest, payload: DeviceIn):
    Device.objects.update_or_create(
        token=payload.token, defaults={"user": current_user(request), "platform": payload.platform}
    )
    return {"ok": True}


@router.post("/devices/remove", response=OkOut, summary="Unregister a push token (on logout)")
def remove_device(request: HttpRequest, payload: DeviceRemoveIn):
    Device.objects.filter(token=payload.token, user=current_user(request)).delete()
    return {"ok": True}
