"""Request and response schemas of the API for professionals' profiles, services, hours and
portfolio.
"""

from datetime import date, datetime, time
from typing import Literal

from ninja import Field, Schema
from pydantic import field_validator, model_validator

from maalem.core.media import absolute_media_url
from maalem.core.schemas import CategoryOut, CityOut, DistrictOut

from .models import ProviderProfile

SpokenLanguage = Literal["ar", "fr", "es", "en", "zgh"]


def _default_languages() -> list[SpokenLanguage]:
    return ["ar", "fr"]


class ServiceOut(Schema):
    id: int
    category: CategoryOut
    title: str
    description: str
    pricing_unit: str
    price_amount: int | None
    estimated_duration_minutes: int
    is_active: bool


class PortfolioOut(Schema):
    id: int
    image_url: str | None
    caption: str
    category: str | None

    @staticmethod
    def resolve_image_url(obj) -> str | None:
        return absolute_media_url(obj.image)

    @staticmethod
    def resolve_category(obj) -> str | None:
        return obj.category.slug if obj.category_id else None


class AvailabilityRuleSchema(Schema):
    weekday: int = Field(ge=0, le=6)
    start_time: time
    end_time: time


class ProviderCardOut(Schema):
    slug: str
    display_name: str
    headline: str
    avatar_url: str | None
    city: CityOut
    categories: list[CategoryOut]
    rating_avg: float
    rating_count: int
    completed_jobs: int
    years_experience: int
    is_verified: bool
    accepts_consultations: bool
    consultation_price: int
    starting_price: int | None = None

    @staticmethod
    def resolve_avatar_url(obj: ProviderProfile) -> str | None:
        return absolute_media_url(obj.avatar)

    @staticmethod
    def resolve_categories(obj: ProviderProfile) -> list[object]:
        return list(obj.categories.all())

    @staticmethod
    def resolve_starting_price(obj: ProviderProfile) -> int | None:
        return getattr(obj, "starting_price", None)


class ProviderDetailOut(ProviderCardOut):
    bio: str
    languages: list[str]
    districts: list[DistrictOut]
    consultation_mode: str
    consultation_duration_minutes: int
    services: list[ServiceOut]
    portfolio: list[PortfolioOut]
    availability: list[AvailabilityRuleSchema]
    member_since: datetime

    @staticmethod
    def resolve_districts(obj: ProviderProfile) -> list[object]:
        return list(obj.districts.all())

    @staticmethod
    def resolve_services(obj: ProviderProfile) -> list[object]:
        return [s for s in obj.services.all() if s.is_active]

    @staticmethod
    def resolve_portfolio(obj: ProviderProfile) -> list[object]:
        return list(obj.portfolio.all())

    @staticmethod
    def resolve_availability(obj: ProviderProfile) -> list[object]:
        return list(obj.availability_rules.all())

    @staticmethod
    def resolve_member_since(obj: ProviderProfile) -> datetime:
        return obj.created_at

    @staticmethod
    def resolve_starting_price(obj: ProviderProfile) -> int | None:
        prices = [s.price_amount for s in obj.services.all() if s.is_active and s.price_amount]
        return min(prices) if prices else None


class ProviderFilters(Schema):
    q: str | None = Field(None, max_length=100, description="Free text (name, headline, services)")
    city: str | None = None
    category: str | None = None
    district: str | None = None
    min_rating: float | None = Field(None, ge=0, le=5)
    max_price: int | None = Field(None, ge=0, description="Maximum starting price, centimes")
    available_on: date | None = Field(None, description="Works on this weekday")
    consultations: bool | None = None
    verified: bool | None = None
    sort: Literal["recommended", "rating", "price", "reviews", "newest"] = "recommended"


class SlotDayOut(Schema):
    date: date
    slots: list[datetime]


class ReviewPublicOut(Schema):
    id: int
    rating: int
    comment: str
    customer_name: str
    provider_reply: str
    replied_at: datetime | None
    created_at: datetime
    service_title: str

    @staticmethod
    def resolve_customer_name(obj) -> str:
        parts = obj.customer.full_name.split()
        if not parts:
            return "Client"
        return parts[0] + (f" {parts[-1][0]}." if len(parts) > 1 else "")

    @staticmethod
    def resolve_service_title(obj) -> str:
        return obj.booking.title


# --- Professional self-management ------------------------------------------------------


class ProviderPrivateOut(ProviderDetailOut):
    status: str
    payout_account_holder: str
    payout_rib_last4: str
    all_services: list[ServiceOut]

    @staticmethod
    def resolve_payout_rib_last4(obj: ProviderProfile) -> str:
        return obj.payout_rib[-4:] if obj.payout_rib else ""

    @staticmethod
    def resolve_all_services(obj: ProviderProfile) -> list[object]:
        return list(obj.services.all())


class ProviderProfileIn(Schema):
    display_name: str = Field(min_length=2, max_length=120)
    headline: str = Field("", max_length=160)
    bio: str = Field("", max_length=3000)
    city: str | None = Field(None, description="City slug; the default city when left out")
    categories: list[str] = Field(min_length=1, max_length=8)
    districts: list[str] = Field(default_factory=list)
    years_experience: int = Field(0, ge=0, le=70)
    languages: list[SpokenLanguage] = Field(default_factory=_default_languages)
    accepts_consultations: bool = True
    consultation_price: int = Field(0, ge=0)
    consultation_mode: Literal["on_site", "remote", "both"] = "on_site"
    consultation_duration_minutes: int = Field(30, ge=15, le=240)


class ProviderProfileUpdateIn(Schema):
    display_name: str | None = Field(None, min_length=2, max_length=120)
    headline: str | None = Field(None, max_length=160)
    bio: str | None = Field(None, max_length=3000)
    categories: list[str] | None = Field(None, min_length=1, max_length=8)
    districts: list[str] | None = None
    years_experience: int | None = Field(None, ge=0, le=70)
    languages: list[SpokenLanguage] | None = None
    accepts_consultations: bool | None = None
    consultation_price: int | None = Field(None, ge=0)
    consultation_mode: Literal["on_site", "remote", "both"] | None = None
    consultation_duration_minutes: int | None = Field(None, ge=15, le=240)
    payout_account_holder: str | None = Field(None, max_length=120)
    payout_rib: str | None = None


class ServiceIn(Schema):
    category: str
    title: str = Field(min_length=3, max_length=120)
    description: str = Field("", max_length=2000)
    pricing_unit: Literal["fixed", "hourly", "per_sqm", "on_quote"]
    price_amount: int | None = Field(None, gt=0, le=10_000_000)
    estimated_duration_minutes: int = Field(60, ge=15, le=12 * 60)
    is_active: bool = True

    @model_validator(mode="after")
    def _price_matches_unit(self) -> ServiceIn:
        if self.pricing_unit == "on_quote":
            self.price_amount = None
        elif self.price_amount is None:
            raise ValueError("price_amount is required unless the service is priced on quote.")
        return self


class ServiceUpdateIn(Schema):
    title: str | None = Field(None, min_length=3, max_length=120)
    description: str | None = Field(None, max_length=2000)
    pricing_unit: Literal["fixed", "hourly", "per_sqm", "on_quote"] | None = None
    price_amount: int | None = Field(None, gt=0, le=10_000_000)
    estimated_duration_minutes: int | None = Field(None, ge=15, le=12 * 60)
    is_active: bool | None = None


class AvailabilityIn(Schema):
    rules: list[AvailabilityRuleSchema] = Field(max_length=50)


class TimeOffIn(Schema):
    starts_at: datetime
    ends_at: datetime
    reason: str = Field("", max_length=120)

    @field_validator("ends_at")
    @classmethod
    def _after_start(cls, value: datetime, info) -> datetime:
        start = info.data.get("starts_at")
        if start and value <= start:
            raise ValueError("ends_at must be after starts_at")
        return value


class TimeOffOut(Schema):
    id: int
    starts_at: datetime
    ends_at: datetime
    reason: str
