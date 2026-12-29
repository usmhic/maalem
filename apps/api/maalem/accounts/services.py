"""What staff can do to an account: suspend it, restore it, and choose who else is staff."""

from __future__ import annotations

from django.db import transaction

from maalem.core.errors import ApiError, Forbidden
from maalem.notifications.services import notify

from .models import User
from .tokens import revoke_all_sessions


def _check(user: User, staff: User) -> None:
    if user.pk == staff.pk:
        raise ApiError("own_account", "You cannot do this to your own account.", status=409)
    if user.is_staff and not staff.is_superuser:
        raise Forbidden("Only an administrator can change a staff account.")


def suspend_account(user: User, staff: User, reason: str = "") -> User:
    """Sign a user out everywhere and refuse them until they are restored. A suspended professional
    can no longer be found or booked. The user is told why by email.
    """
    _check(user, staff)
    if not user.is_active:
        return user
    with transaction.atomic():
        user.is_active = False
        user.save(update_fields=["is_active"])
        revoke_all_sessions(user)
        notify(user, "account_suspended", note=reason)
    return user


def restore_account(user: User, staff: User) -> User:
    """Let a suspended user sign in again, and tell them."""
    _check(user, staff)
    if user.is_active:
        return user
    with transaction.atomic():
        user.is_active = True
        user.save(update_fields=["is_active"])
        notify(user, "account_restored")
    return user


def set_staff(user: User, admin: User, is_staff: bool) -> User:
    """Make a user staff, or no longer staff. Their sessions end, so that every device sees it."""
    if not admin.is_superuser:
        raise Forbidden("Only an administrator can choose the staff.")
    _check(user, admin)
    with transaction.atomic():
        user.is_staff = is_staff
        if not is_staff:
            user.is_superuser = False
        user.save(update_fields=["is_staff", "is_superuser"])
        revoke_all_sessions(user)
    return user
