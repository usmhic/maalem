"""Shared fixtures.

The database is migrated before tests, so Tangier, its districts, the service
categories and the default fee policies (data migrations) are always present.
"""

import json
from datetime import datetime, time, timedelta
from typing import Any
from zoneinfo import ZoneInfo

import pytest
from django.core.cache import cache
from django.test import Client
from django.utils import timezone

from maalem.accounts.models import User
from maalem.accounts.tokens import create_access_token
from maalem.catalog.models import ServiceCategory
from maalem.geo.models import City
from maalem.providers.models import AvailabilityRule, ProviderProfile, ProviderService, ProviderStatus

TZ = ZoneInfo("Africa/Casablanca")


class Api:
    """Small JSON client for ``/api/v1``."""

    def __init__(self, user: User | None = None, language: str = "fr") -> None:
        self.client = Client(HTTP_ACCEPT_LANGUAGE=language)
        self.user = user

    def _headers(self) -> dict[str, str]:
        if self.user is None:
            return {}
        self.user.refresh_from_db(fields=["token_version"])
        return {"HTTP_AUTHORIZATION": f"Bearer {create_access_token(self.user)}"}

    def _call(self, method: str, path: str, data: Any = None, **extra: Any) -> Any:
        url = path if path.startswith(("/api/", "/pay/", "/health/")) else f"/api/v1{path}"
        kwargs: dict[str, Any] = {**self._headers(), **extra}
        if method in {"post", "put", "patch"}:
            if "files" in kwargs:
                kwargs.pop("files")
                return getattr(self.client, method)(url, data=data, **kwargs)
            kwargs["content_type"] = "application/json"
            return getattr(self.client, method)(url, data=json.dumps(data or {}, default=str), **kwargs)
        return getattr(self.client, method)(url, data=data, **kwargs)

    def get(self, path: str, data: Any = None, **extra: Any) -> Any:
        return self._call("get", path, data, **extra)

    def post(self, path: str, data: Any = None, **extra: Any) -> Any:
        return self._call("post", path, data, **extra)

    def put(self, path: str, data: Any = None, **extra: Any) -> Any:
        return self._call("put", path, data, **extra)

    def patch(self, path: str, data: Any = None, **extra: Any) -> Any:
        return self._call("patch", path, data, **extra)

    def delete(self, path: str, **extra: Any) -> Any:
        return self._call("delete", path, None, **extra)


def ok(response: Any, status: int = 200) -> Any:
    assert response.status_code == status, (response.status_code, response.content[:2000])
    return response.json() if response.content else None


def error_code(response: Any, status: int) -> str:
    assert response.status_code == status, (response.status_code, response.content[:2000])
    body = response.json()
    assert set(body) >= {"code", "detail", "errors"}
    return str(body["code"])


def next_slot(days: int = 2, hour: int = 10) -> datetime:
    day = timezone.now().astimezone(TZ).date() + timedelta(days=days)
    return datetime.combine(day, time(hour), tzinfo=TZ)


@pytest.fixture(autouse=True)
def _isolation(settings, db):
    settings.TASKS = {"default": {"BACKEND": "django.tasks.backends.immediate.ImmediateBackend"}}
    settings.PAYMENT_GATEWAYS = ["sandbox"]
    cache.clear()


@pytest.fixture
def tangier() -> City:
    return City.objects.get(slug="tanger")


@pytest.fixture
def make_user(tangier):
    counter = {"n": 0}

    def factory(name: str = "Client", **extra: Any) -> User:
        counter["n"] += 1
        email = extra.pop("email", f"user{counter['n']}@example.ma")
        extra.setdefault("phone", "+212612345678")
        return User.objects.create_user(
            email=email, password="Str0ng-pass!", full_name=name, city=tangier, **extra
        )

    return factory


@pytest.fixture
def customer(make_user) -> User:
    return make_user("Amina Customer")


@pytest.fixture
def staff(make_user) -> User:
    return make_user("Staff", is_staff=True)


@pytest.fixture
def provider(make_user, tangier) -> ProviderProfile:
    user = make_user("Youssef Pro", phone="+212698765432")
    profile = ProviderProfile.objects.create(
        user=user,
        slug="youssef-plomberie",
        display_name="Youssef Plomberie",
        headline="Plombier",
        city=tangier,
        status=ProviderStatus.APPROVED,
        consultation_price=5000,
        consultation_duration_minutes=30,
        payout_account_holder="Youssef",
        payout_rib="0" * 24,
    )
    plumbing = ServiceCategory.objects.get(slug="plomberie")
    profile.categories.set([plumbing])
    ProviderService.objects.create(
        provider=profile,
        category=plumbing,
        title="Réparation de fuite",
        pricing_unit="fixed",
        price_amount=40000,
        estimated_duration_minutes=60,
    )
    ProviderService.objects.create(
        provider=profile,
        category=plumbing,
        title="Rénovation",
        pricing_unit="on_quote",
        estimated_duration_minutes=120,
    )
    for weekday in range(7):
        AvailabilityRule.objects.create(
            provider=profile, weekday=weekday, start_time=time(8), end_time=time(20)
        )
    return profile


@pytest.fixture
def fixed_service(provider) -> ProviderService:
    return provider.services.get(pricing_unit="fixed")


def booking_payload(provider: ProviderProfile, **overrides: Any) -> dict[str, Any]:
    service = provider.services.get(pricing_unit="fixed")
    payload = {
        "provider": provider.slug,
        "kind": "service",
        "service_id": service.pk,
        "scheduled_start": next_slot().isoformat(),
        "district": "centre-ville",
        "address_line": "12 rue de Fès, appartement 4",
        "description": "Fuite sous l'évier de la cuisine depuis hier.",
    }
    payload.update(overrides)
    return payload
