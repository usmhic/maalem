"""Request authentication and role-based access control helpers."""

from __future__ import annotations

from typing import TYPE_CHECKING

import jwt
from django.http import HttpRequest
from ninja.security import HttpBearer

from .errors import ApiError, Forbidden

if TYPE_CHECKING:
    from maalem.accounts.models import User
    from maalem.providers.models import ProviderProfile


class JWTAuth(HttpBearer):
    """Bearer authentication with the API's access tokens. Rejects inactive users and tokens issued
    before the user's last sign-out everywhere.
    """

    def authenticate(self, request: HttpRequest, token: str) -> User | None:
        from maalem.accounts.models import User
        from maalem.accounts.tokens import decode_access_token

        try:
            payload = decode_access_token(token)
            user = User.objects.select_related("provider_profile").get(pk=int(payload["sub"]), is_active=True)
        except jwt.PyJWTError, User.DoesNotExist, ValueError:
            return None
        if payload.get("ver") != user.token_version:
            return None
        request.user = user
        return user


jwt_auth = JWTAuth()


def current_user(request: HttpRequest) -> User:
    """The authenticated user of a request that passed ``jwt_auth``."""
    return request.auth  # type: ignore[attr-defined,no-any-return]


def require_provider(request: HttpRequest) -> ProviderProfile:
    """Return the caller's provider profile or fail with 403 (role: provider)."""
    profile = getattr(current_user(request), "provider_profile", None)
    if profile is None:
        raise ApiError("provider_profile_required", "Create a professional profile first.", status=403)
    return profile


def require_admin(request: HttpRequest) -> User:
    """Return the caller if they are an administrator (role: admin), who chooses the staff and sets
    cities, categories and fees.
    """
    user = require_staff(request)
    if not user.is_superuser:
        raise Forbidden("Only an administrator can do this.")
    return user


def require_staff(request: HttpRequest) -> User:
    """Return the caller if they are back-office staff (role: staff)."""
    user = current_user(request)
    if not user.is_staff:
        raise Forbidden()
    return user
