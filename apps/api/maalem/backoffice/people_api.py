"""Every account, for staff: finding one, suspending it, and choosing who is staff."""

from typing import Literal

from django.db.models import Count, Q, QuerySet
from django.http import HttpRequest
from ninja import Router
from ninja.pagination import PageNumberPagination, paginate

from maalem.accounts import services
from maalem.accounts.models import User
from maalem.core.auth import jwt_auth, require_staff
from maalem.core.errors import NotFound
from maalem.core.schemas import NoteIn

from .schemas import StaffUserOut
from .services import accounts, record

router = Router(tags=["back office"], auth=jwt_auth)


def _users() -> QuerySet[User]:
    return accounts().select_related("city", "provider_profile").annotate(booking_count=Count("bookings"))


def _user(user_id: int) -> User:
    user = _users().filter(pk=user_id).first()
    if user is None:
        raise NotFound("Unknown account.")
    return user


@router.get("", response=list[StaffUserOut], summary="Accounts")
@paginate(PageNumberPagination, page_size=50)
def list_users(
    request: HttpRequest,
    q: str = "",
    role: Literal["", "customer", "provider", "staff"] = "",
    state: Literal["", "active", "suspended"] = "",
):
    """Accounts, newest first, found by name, email or phone. ``customer`` leaves out professionals
    and staff. Paginated.
    """
    require_staff(request)
    users = _users().order_by("-date_joined", "-pk")
    if term := q.strip():
        users = users.filter(
            Q(email__icontains=term)
            | Q(full_name__icontains=term)
            | Q(phone__icontains=term.replace(" ", ""))
            | Q(provider_profile__display_name__icontains=term)
        )
    if role == "customer":
        users = users.filter(provider_profile__isnull=True, is_staff=False)
    elif role == "provider":
        users = users.filter(provider_profile__isnull=False)
    elif role == "staff":
        users = users.filter(is_staff=True)
    if state:
        users = users.filter(is_active=state == "active")
    return users


@router.post("/{user_id}/suspend", response=StaffUserOut, summary="Suspend an account")
def suspend(request: HttpRequest, user_id: int, payload: NoteIn):
    """Sign someone out everywhere and refuse them until they are restored. The note is sent to them."""
    staff = require_staff(request)
    user = services.suspend_account(_user(user_id), staff, payload.note)
    record(staff, "user.suspend", user.email, payload.note)
    return user


@router.post("/{user_id}/restore", response=StaffUserOut, summary="Restore a suspended account")
def restore(request: HttpRequest, user_id: int):
    """Let a suspended user sign in again."""
    staff = require_staff(request)
    user = services.restore_account(_user(user_id), staff)
    record(staff, "user.restore", user.email)
    return user


@router.post("/{user_id}/staff", response=StaffUserOut, summary="Choose who is staff")
def set_staff(request: HttpRequest, user_id: int, is_staff: bool):
    """Make someone staff, or no longer staff. Administrators only. They sign in again."""
    admin = require_staff(request)
    user = services.set_staff(_user(user_id), admin, is_staff)
    record(admin, "user.staff_add" if is_staff else "user.staff_remove", user.email)
    return user
