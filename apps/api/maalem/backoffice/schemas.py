"""Request and response schemas of the back office."""

from datetime import date, datetime
from decimal import Decimal
from typing import Literal
from zoneinfo import available_timezones

from ninja import Field, Schema
from pydantic import field_validator

from maalem.accounts.models import User
from maalem.bookings.models import Booking
from maalem.bookings.schemas import BookingDetailOut
from maalem.catalog.models import ServiceCategory
from maalem.disputes.models import DisputeResolution
from maalem.geo.models import City
from maalem.payments.models import FeePolicy, Payout, Refund
from maalem.providers.models import ProviderProfile

from .models import StaffAction

# --- Overview -----------------------------------------------------------------------------


class StatsOut(Schema):
    providers_pending: int
    providers_approved: int
    bookings_last_30_days: int
    completed_last_30_days: int
    gross_volume_last_30_days: int
    platform_revenue_last_30_days: int
    open_disputes: int
    payouts_requested: int
    payouts_requested_amount: int
    refunds_to_process: int
    accounts: int
    accounts_last_30_days: int


class TrendIn(Schema):
    days: int = Field(30, ge=7, le=90)


class DayOut(Schema):
    day: date
    bookings: int
    accounts: int
    gross_volume: int
    platform_revenue: int


class StaffActionOut(Schema):
    id: int
    created_at: datetime
    actor: str
    action: str
    target: str
    note: str

    @staticmethod
    def resolve_actor(obj: StaffAction) -> str:
        return obj.actor.full_name if obj.actor else ""


# --- People -------------------------------------------------------------------------------


class StaffUserOut(Schema):
    id: int
    full_name: str
    email: str
    phone: str
    city: str | None
    preferred_language: str
    roles: list[str]
    is_active: bool
    bookings: int = Field(description="Bookings made as a customer")
    provider_slug: str | None
    provider_name: str | None
    provider_status: str | None
    date_joined: datetime
    last_login: datetime | None

    @staticmethod
    def resolve_city(obj: User) -> str | None:
        return obj.city.name if obj.city else None

    @staticmethod
    def resolve_bookings(obj: User) -> int:
        return getattr(obj, "booking_count", 0)

    @staticmethod
    def resolve_provider_slug(obj: User) -> str | None:
        return obj.provider_or_none.slug if obj.provider_or_none else None

    @staticmethod
    def resolve_provider_name(obj: User) -> str | None:
        return obj.provider_or_none.display_name if obj.provider_or_none else None

    @staticmethod
    def resolve_provider_status(obj: User) -> str | None:
        return obj.provider_or_none.status if obj.provider_or_none else None


class StaffProviderOut(Schema):
    slug: str
    display_name: str
    email: str
    phone: str
    city: str
    categories: list[str]
    status: str
    is_verified: bool
    rating_avg: float
    rating_count: int
    completed_jobs: int
    created_at: datetime

    @staticmethod
    def resolve_email(obj: ProviderProfile) -> str:
        return obj.user.email

    @staticmethod
    def resolve_phone(obj: ProviderProfile) -> str:
        return obj.user.phone

    @staticmethod
    def resolve_city(obj: ProviderProfile) -> str:
        return obj.city.slug

    @staticmethod
    def resolve_categories(obj: ProviderProfile) -> list[str]:
        return [c.slug for c in obj.categories.all()]


# --- Bookings, disputes and money ------------------------------------------------------------


class StaffPersonOut(Schema):
    name: str
    email: str
    phone: str


class StaffBookingOut(Schema):
    reference: str
    kind: str
    status: str
    title: str
    category: str
    city: str
    scheduled_start: datetime
    customer_name: str
    provider_name: str
    provider_slug: str
    base_amount: int | None
    created_at: datetime

    @staticmethod
    def resolve_category(obj: Booking) -> str:
        return obj.category.name

    @staticmethod
    def resolve_city(obj: Booking) -> str:
        return obj.provider.city.name

    @staticmethod
    def resolve_customer_name(obj: Booking) -> str:
        return obj.customer.full_name

    @staticmethod
    def resolve_provider_name(obj: Booking) -> str:
        return obj.provider.display_name

    @staticmethod
    def resolve_provider_slug(obj: Booking) -> str:
        return obj.provider.slug


class StaffPaymentOut(Schema):
    reference: str
    gateway: str
    status: str
    total_amount: int
    refunded_amount: int
    paid_at: datetime | None
    created_at: datetime


class StaffBookingDetailOut(BookingDetailOut):
    customer: StaffPersonOut
    professional: StaffPersonOut
    payments: list[StaffPaymentOut]
    can_cancel: bool


class ResolveIn(Schema):
    resolution: DisputeResolution
    refund_amount: int = Field(0, ge=0)
    note: str = Field("", max_length=2000)


class StaffPayoutOut(Schema):
    reference: str
    provider_name: str
    provider_slug: str
    amount: int
    status: str
    account_holder: str
    rib: str
    note: str
    processed_at: datetime | None
    created_at: datetime

    @staticmethod
    def resolve_provider_name(obj: Payout) -> str:
        return obj.provider.display_name

    @staticmethod
    def resolve_provider_slug(obj: Payout) -> str:
        return obj.provider.slug


class StaffRefundOut(Schema):
    id: int
    booking_reference: str
    customer_name: str
    payment_reference: str
    gateway: str
    amount: int
    reason: str
    status: str
    gateway_reference: str
    created_at: datetime

    @staticmethod
    def resolve_booking_reference(obj: Refund) -> str:
        return obj.payment.booking.reference

    @staticmethod
    def resolve_customer_name(obj: Refund) -> str:
        return obj.payment.customer.full_name

    @staticmethod
    def resolve_payment_reference(obj: Refund) -> str:
        return obj.payment.reference

    @staticmethod
    def resolve_gateway(obj: Refund) -> str:
        return obj.payment.gateway


class ReviewFilters(Schema):
    q: str = ""
    max_rating: int | None = Field(None, ge=1, le=5)
    published: bool | None = None


# --- Cities, categories and fees ----------------------------------------------------------------


class NamesIn(Schema):
    """Names in the four languages. English and Spanish fall back to French."""

    name_fr: str = Field(min_length=2, max_length=120)
    name_ar: str = Field(min_length=2, max_length=120)
    name_en: str = Field("", max_length=120)
    name_es: str = Field("", max_length=120)


class NamesUpdateIn(Schema):
    name_fr: str | None = Field(None, min_length=2, max_length=120)
    name_ar: str | None = Field(None, min_length=2, max_length=120)
    name_en: str | None = Field(None, max_length=120)
    name_es: str | None = Field(None, max_length=120)


class NamesOut(Schema):
    slug: str
    name: str = Field(description="In the request's language")
    name_fr: str
    name_ar: str
    name_en: str
    name_es: str
    is_active: bool


class StaffDistrictOut(NamesOut):
    id: int


class StaffCityOut(NamesOut):
    country: str
    timezone: str
    sort_order: int
    districts: int
    professionals: int

    @staticmethod
    def resolve_districts(obj: City) -> int:
        return len([d for d in obj.districts.all() if d.is_active])

    @staticmethod
    def resolve_professionals(obj: City) -> int:
        return getattr(obj, "professional_count", 0)


class StaffCityDetailOut(StaffCityOut):
    district_list: list[StaffDistrictOut]

    @staticmethod
    def resolve_district_list(obj: City) -> list[object]:
        return list(obj.districts.all())


def _timezone(value: str | None) -> str | None:
    if value is not None and value not in available_timezones():
        raise ValueError("Unknown time zone.")
    return value


class CityIn(NamesIn):
    country: str = Field("MA", pattern="^[A-Z]{2}$")
    timezone: str = "Africa/Casablanca"
    sort_order: int = Field(0, ge=0, le=1000)

    _known_timezone = field_validator("timezone")(_timezone)


class CityUpdateIn(NamesUpdateIn):
    timezone: str | None = None
    sort_order: int | None = Field(None, ge=0, le=1000)
    is_active: bool | None = None

    _known_timezone = field_validator("timezone")(_timezone)


class DistrictUpdateIn(NamesUpdateIn):
    is_active: bool | None = None


class StaffCategoryOut(NamesOut):
    description_fr: str
    description_ar: str
    description_en: str
    description_es: str
    icon: str
    sort_order: int
    consultation_price_max: int
    professionals: int

    @staticmethod
    def resolve_professionals(obj: ServiceCategory) -> int:
        return getattr(obj, "professional_count", 0)


class CategoryIn(NamesIn):
    description_fr: str = Field("", max_length=255)
    description_ar: str = Field("", max_length=255)
    description_en: str = Field("", max_length=255)
    description_es: str = Field("", max_length=255)
    icon: str = Field(min_length=2, max_length=40, description="Icon key understood by the clients")
    sort_order: int = Field(0, ge=0, le=1000)
    consultation_price_max: int = Field(20000, ge=0, le=10_000_000, description="Centimes")


class CategoryUpdateIn(NamesUpdateIn):
    description_fr: str | None = Field(None, max_length=255)
    description_ar: str | None = Field(None, max_length=255)
    description_en: str | None = Field(None, max_length=255)
    description_es: str | None = Field(None, max_length=255)
    icon: str | None = Field(None, min_length=2, max_length=40)
    sort_order: int | None = Field(None, ge=0, le=1000)
    consultation_price_max: int | None = Field(None, ge=0, le=10_000_000)
    is_active: bool | None = None


def _percent(default: Decimal) -> Decimal:
    return Field(default, ge=0, le=100, max_digits=5, decimal_places=2)  # type: ignore[no-any-return]


class FeePolicyIn(Schema):
    """A whole fee policy: whatever is left out takes its default. Amounts are in centimes."""

    name: str = Field(min_length=2, max_length=120)
    is_active: bool = True
    priority: int = Field(0, ge=-1000, le=1000)
    city: str | None = Field(None, description="City slug; every city when empty")
    category: str | None = Field(None, description="Category slug; every category when empty")
    booking_kind: Literal["", "consultation", "service"] = ""
    valid_from: datetime | None = None
    valid_until: datetime | None = None
    customer_fee_percent: Decimal = _percent(Decimal(0))
    customer_fee_fixed: int = Field(0, ge=0, le=10_000_000)
    customer_fee_min: int = Field(0, ge=0, le=10_000_000)
    customer_fee_max: int | None = Field(None, ge=0, le=10_000_000)
    provider_commission_percent: Decimal = _percent(Decimal(0))
    provider_commission_fixed: int = Field(0, ge=0, le=10_000_000)
    free_cancellation_hours: int = Field(24, ge=0, le=720)
    late_cancellation_provider_percent: Decimal = _percent(Decimal(20))
    dispute_window_hours: int = Field(48, ge=1, le=720)


class FeePolicyOut(Schema):
    id: int
    name: str
    is_active: bool
    priority: int
    city: str | None
    category: str | None
    booking_kind: str
    valid_from: datetime
    valid_until: datetime | None
    customer_fee_percent: Decimal
    customer_fee_fixed: int
    customer_fee_min: int
    customer_fee_max: int | None
    provider_commission_percent: Decimal
    provider_commission_fixed: int
    free_cancellation_hours: int
    late_cancellation_provider_percent: Decimal
    dispute_window_hours: int

    @staticmethod
    def resolve_city(obj: FeePolicy) -> str | None:
        return obj.city.slug if obj.city else None

    @staticmethod
    def resolve_category(obj: FeePolicy) -> str | None:
        return obj.category.slug if obj.category else None
