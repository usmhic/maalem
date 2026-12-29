"""Authentication (``/auth``) and the current user's account (``/me``)."""

from datetime import datetime
from typing import Literal

from django.conf import settings
from django.contrib.auth import authenticate
from django.contrib.auth.password_validation import validate_password
from django.core.exceptions import ValidationError as DjangoValidationError
from django.core.validators import validate_email
from django.db import transaction
from django.http import HttpRequest
from django.utils import timezone
from ninja import Field, Router, Schema, Status
from pydantic import field_validator

from maalem.core.auth import current_user, jwt_auth
from maalem.core.errors import ApiError
from maalem.core.phone import normalize_moroccan_phone
from maalem.core.schemas import OkOut
from maalem.core.throttling import VisitorLimit
from maalem.geo.models import City

from . import password_reset, tokens
from .models import DELETED_EMAIL_DOMAIN, User

router = Router(tags=["auth"])
me_router = Router(tags=["account"], auth=jwt_auth)


def _email(value: str) -> str:
    value = value.strip().lower()
    try:
        validate_email(value)
    except DjangoValidationError as exc:
        raise ValueError("Enter a valid email address.") from exc
    return value


def _phone(value: str) -> str:
    return normalize_moroccan_phone(value) if value.strip() else ""


class MeOut(Schema):
    id: int
    email: str
    full_name: str
    phone: str
    preferred_language: str
    roles: list[str]
    city: str | None
    provider_slug: str | None
    provider_status: str | None
    date_joined: datetime

    @staticmethod
    def resolve_city(obj: User) -> str | None:
        return obj.city.slug if obj.city else None

    @staticmethod
    def resolve_provider_slug(obj: User) -> str | None:
        profile = obj.provider_or_none
        return profile.slug if profile else None

    @staticmethod
    def resolve_provider_status(obj: User) -> str | None:
        profile = obj.provider_or_none
        return profile.status if profile else None


class TokenOut(Schema):
    access_token: str
    refresh_token: str
    token_type: str
    expires_in: int
    user: MeOut


class RegisterIn(Schema):
    full_name: str = Field(min_length=2, max_length=150)
    email: str = Field(max_length=254)
    password: str = Field(min_length=8, max_length=128)
    phone: str = ""
    preferred_language: Literal["fr", "ar", "en", "es"] = "fr"
    city: str | None = Field(None, description="City slug; the default city when left out")

    @field_validator("email")
    @classmethod
    def _check_email(cls, value: str) -> str:
        return _email(value)

    @field_validator("phone")
    @classmethod
    def _check_phone(cls, value: str) -> str:
        return _phone(value)


class LoginIn(Schema):
    email: str
    password: str


class RefreshIn(Schema):
    refresh_token: str


class MeUpdateIn(Schema):
    full_name: str | None = Field(None, min_length=2, max_length=150)
    phone: str | None = None
    preferred_language: Literal["fr", "ar", "en", "es"] | None = None
    city: str | None = None

    @field_validator("phone")
    @classmethod
    def _check_phone(cls, value: str | None) -> str | None:
        return None if value is None else _phone(value)


class PasswordChangeIn(Schema):
    current_password: str
    new_password: str = Field(min_length=8, max_length=128)


class PasswordForgotIn(Schema):
    email: str = Field(max_length=254)

    @field_validator("email")
    @classmethod
    def _check_email(cls, value: str) -> str:
        return _email(value)


class PasswordResetIn(Schema):
    token: str = Field(max_length=200)
    new_password: str = Field(min_length=8, max_length=128)


def _check_password(password: str, user: User | None = None) -> None:
    try:
        validate_password(password, user)
    except DjangoValidationError as exc:
        raise ApiError(
            "weak_password", " ".join(exc.messages), errors=[{"field": "password", "messages": exc.messages}]
        ) from exc


def _token_response(user: User, pair: tokens.TokenPair) -> dict[str, object]:
    return {
        "access_token": pair.access_token,
        "refresh_token": pair.refresh_token,
        "token_type": pair.token_type,
        "expires_in": pair.expires_in,
        "user": user,
    }


def _open_city(slug: str | None) -> City | None:
    """The open city asked for, or the default one."""
    cities = City.objects.filter(is_active=True)
    return (
        cities.filter(slug=slug or settings.DEFAULT_CITY_SLUG).first()
        or cities.filter(slug=settings.DEFAULT_CITY_SLUG).first()
        or cities.order_by("sort_order").first()
    )


def _user_agent(request: HttpRequest) -> str:
    return request.headers.get("User-Agent", "")


@router.post(
    "/register",
    response={201: TokenOut},
    throttle=[VisitorLimit("register", "20/h")],
    summary="Create a customer account",
)
def register(request: HttpRequest, payload: RegisterIn):
    """Create a customer account and return tokens. Fails with ``email_taken`` (409) when the email
    is already used.
    """
    if User.objects.filter(email=payload.email).exists():
        raise ApiError("email_taken", "An account already exists with this email.", status=409)
    candidate = User(email=payload.email, full_name=payload.full_name)
    _check_password(payload.password, candidate)
    with transaction.atomic():
        user = User.objects.create_user(
            email=payload.email,
            password=payload.password,
            full_name=payload.full_name,
            phone=payload.phone,
            preferred_language=payload.preferred_language,
            city=_open_city(payload.city),
        )
        pair = tokens.issue_tokens(user, _user_agent(request))
    return Status(201, _token_response(user, pair))


@router.post("/login", response=TokenOut, throttle=[VisitorLimit("login", "10/m")], summary="Log in")
def login(request: HttpRequest, payload: LoginIn):
    """Exchange an email and password for an access token and a refresh token. A suspended account
    gets ``account_suspended`` (403), and only once its password is right.
    """
    email = payload.email.strip().lower()
    user = authenticate(request, username=email, password=payload.password)
    if user is None:
        suspended = User.objects.filter(email=email, is_active=False).first()
        if suspended is not None and suspended.check_password(payload.password):
            raise ApiError("account_suspended", "This account is suspended.", status=403)
        raise ApiError("invalid_credentials", "Incorrect email or password.", status=401)
    User.objects.filter(pk=user.pk).update(last_login=timezone.now())
    return _token_response(user, tokens.issue_tokens(user, _user_agent(request)))


@router.post(
    "/refresh", response=TokenOut, throttle=[VisitorLimit("refresh", "30/m")], summary="Rotate tokens"
)
def refresh(request: HttpRequest, payload: RefreshIn):
    """Exchange a refresh token for a new pair. Each refresh token works once; reusing one signs out
    that session.
    """
    try:
        pair = tokens.rotate_refresh_token(payload.refresh_token, _user_agent(request))
    except tokens.InvalidRefreshToken as exc:
        raise ApiError("invalid_refresh_token", "Please log in again.", status=401) from exc
    user = User.objects.select_related("provider_profile", "city").get(
        refresh_tokens__token_hash=tokens._hash(pair.refresh_token)
    )
    return _token_response(user, pair)


@router.post("/logout", response=OkOut, summary="Revoke a refresh token")
def logout(request: HttpRequest, payload: RefreshIn):
    """Revoke a refresh token and the session it belongs to."""
    tokens.revoke_refresh_token(payload.refresh_token)
    return {"ok": True}


@router.post(
    "/password/forgot",
    response=OkOut,
    throttle=[VisitorLimit("password_forgot", "10/h")],
    summary="Email a link to reset a forgotten password",
)
def forgot_password(request: HttpRequest, payload: PasswordForgotIn):
    """Send a reset link to this address if it has an account. The answer is the same either way, so
    it does not reveal who has one. The link is valid for an hour.
    """
    password_reset.request_reset(payload.email)
    return {"ok": True}


@router.post(
    "/password/reset",
    response=OkOut,
    throttle=[VisitorLimit("password_reset", "20/h")],
    summary="Set a new password with a reset link",
)
def reset_password(request: HttpRequest, payload: PasswordResetIn):
    """Set a new password with the token of a reset link, and sign out every device. Fails with
    ``invalid_reset_token`` when the link is wrong, already used or older than an hour.
    """
    with transaction.atomic():
        user = password_reset.user_for_token(payload.token)
        if user is None:
            raise ApiError("invalid_reset_token", "This link is no longer valid. Ask for a new one.")
        _check_password(payload.new_password, user)
        user.set_password(payload.new_password)
        user.save(update_fields=["password"])
        tokens.revoke_all_sessions(user)
    return {"ok": True}


@me_router.post("/logout-all", response=OkOut, summary="Log out from every device")
def logout_all(request: HttpRequest):
    """Sign out every device: revoke every refresh token and invalidate access tokens."""
    tokens.revoke_all_sessions(current_user(request))
    return {"ok": True}


@me_router.get("", response=MeOut, summary="Current user")
def me(request: HttpRequest):
    """The signed-in user, with their professional profile status if they have one."""
    return current_user(request)


@me_router.patch("", response=MeOut, summary="Update the current user")
def update_me(request: HttpRequest, payload: MeUpdateIn):
    """Update the signed-in user's name, phone, language or city. Only the fields sent change."""
    user = current_user(request)
    data = payload.dict(exclude_unset=True)
    if "city" in data:
        city = City.objects.filter(slug=data.pop("city"), is_active=True).first()
        if city is None:
            raise ApiError("unknown_city", "This city is not available.")
        user.city = city
    for field, value in data.items():
        if value is not None:
            setattr(user, field, value)
    user.save()
    return user


@me_router.post("/password", response=OkOut, summary="Change password (logs out other devices)")
def change_password(request: HttpRequest, payload: PasswordChangeIn):
    """Change the password after checking the current one. Other devices are signed out."""
    user = current_user(request)
    if not user.check_password(payload.current_password):
        raise ApiError("invalid_credentials", "Your current password is incorrect.", status=400)
    _check_password(payload.new_password, user)
    user.set_password(payload.new_password)
    user.save(update_fields=["password"])
    tokens.revoke_all_sessions(user)
    return {"ok": True}


@me_router.delete("", response=OkOut, summary="Delete the account (anonymises personal data)")
def delete_me(request: HttpRequest):
    """Delete the account by anonymising its personal data. Refused while the user has bookings in
    progress.
    """
    from maalem.bookings.models import SLOT_HOLDING_STATUSES, Booking

    user = current_user(request)
    has_open = (
        Booking.objects.filter(status__in=SLOT_HOLDING_STATUSES).filter(customer=user).exists()
        or Booking.objects.filter(status__in=SLOT_HOLDING_STATUSES, provider__user=user).exists()
    )
    if has_open:
        raise ApiError("open_bookings", "Finish or cancel your open bookings first.", status=409)
    with transaction.atomic():
        tokens.revoke_all_sessions(user)
        user.is_active = False
        user.email = f"deleted-{user.pk}@{DELETED_EMAIL_DOMAIN}"
        user.full_name = "Utilisateur supprimé"
        user.phone = ""
        user.set_unusable_password()
        user.save()
        profile = user.provider_or_none
        if profile is not None:
            profile.status = "suspended"
            profile.save(update_fields=["status", "updated_at"])
    return {"ok": True}
