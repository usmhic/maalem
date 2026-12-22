"""Access and refresh token handling.

* Access tokens are short-lived JWTs (HS256) carrying the user id and the user's
  ``token_version``; bumping the version revokes every outstanding access token.
* Refresh tokens are random opaque strings, stored hashed, rotated on every use.
  Re-using a rotated refresh token revokes its whole family.
"""

from __future__ import annotations

import hashlib
import secrets
from dataclasses import dataclass
from typing import Any

import jwt
from django.conf import settings
from django.db import transaction
from django.utils import timezone

from .models import RefreshToken, User


class InvalidRefreshToken(Exception):
    """The refresh token is unknown, expired or revoked."""

    pass


@dataclass(frozen=True)
class TokenPair:
    """Access and refresh tokens returned on login and refresh."""

    access_token: str
    refresh_token: str
    expires_in: int
    token_type: str = "Bearer"


def _hash(raw: str) -> str:
    return hashlib.sha256(raw.encode()).hexdigest()


def create_access_token(user: User) -> str:
    """Signed, short-lived access token (JWT) for a user."""
    now = timezone.now()
    payload = {
        "sub": str(user.pk),
        "iss": settings.JWT_ISSUER,
        "iat": int(now.timestamp()),
        "exp": int((now + settings.JWT_ACCESS_TTL).timestamp()),
        "ver": user.token_version,
        "typ": "access",
    }
    return jwt.encode(payload, settings.JWT_SECRET, algorithm="HS256")


def decode_access_token(token: str) -> dict[str, Any]:
    """Verify an access token and return its claims. Raises a PyJWT error when it is invalid or
    expired.
    """
    payload: dict[str, Any] = jwt.decode(
        token,
        settings.JWT_SECRET,
        algorithms=["HS256"],
        issuer=settings.JWT_ISSUER,
        options={"require": ["exp", "iat", "sub", "iss"]},
    )
    if payload.get("typ") != "access":
        raise jwt.InvalidTokenError("Not an access token.")
    return payload


def issue_tokens(user: User, user_agent: str = "", family: str | None = None) -> TokenPair:
    """Create a new refresh token (in a new or existing family) and an access token for a user."""
    raw = secrets.token_urlsafe(48)
    RefreshToken.objects.create(
        user=user,
        token_hash=_hash(raw),
        family=family or secrets.token_hex(16),
        expires_at=timezone.now() + settings.JWT_REFRESH_TTL,
        user_agent=user_agent[:255],
    )
    return TokenPair(
        access_token=create_access_token(user),
        refresh_token=raw,
        expires_in=int(settings.JWT_ACCESS_TTL.total_seconds()),
    )


def rotate_refresh_token(raw: str, user_agent: str = "") -> TokenPair:
    """Exchange a refresh token for a new pair. Reusing an already rotated token revokes its whole
    family.
    """
    now = timezone.now()
    with transaction.atomic():
        token = (
            RefreshToken.objects.select_for_update()
            .select_related("user")
            .filter(token_hash=_hash(raw))
            .first()
        )
        if token is not None and token.revoked_at is not None:
            # A rotated token is being replayed: assume it leaked and kill the family.
            RefreshToken.objects.filter(family=token.family, revoked_at__isnull=True).update(revoked_at=now)
        elif token is not None and token.expires_at > now and token.user.is_active:
            token.revoked_at = now
            token.save(update_fields=["revoked_at"])
            return issue_tokens(token.user, user_agent, family=token.family)
    raise InvalidRefreshToken


def revoke_refresh_token(raw: str) -> None:
    """Revoke a refresh token and every token rotated from the same login."""
    token = RefreshToken.objects.filter(token_hash=_hash(raw)).first()
    if token is not None:
        RefreshToken.objects.filter(family=token.family, revoked_at__isnull=True).update(
            revoked_at=timezone.now()
        )


def revoke_all_sessions(user: User) -> None:
    """Sign a user out everywhere: invalidate their access tokens and revoke their refresh tokens."""
    user.token_version += 1
    user.save(update_fields=["token_version"])
    user.refresh_tokens.filter(revoked_at__isnull=True).update(revoked_at=timezone.now())
