"""Request and response schemas of the API for bookings, quotes, estimates and checkout."""

from datetime import datetime
from typing import Literal

from ninja import Field, Schema

from maalem.core.schemas import CategoryOut, DistrictOut


class BookingDraftIn(Schema):
    provider: str = Field(description="Professional slug")
    kind: Literal["service", "consultation"]
    service_id: int | None = None
    category: str | None = Field(None, description="Category slug (consultations)")
    quantity: int = Field(1, ge=1, le=500, description="Hours or square metres")
    scheduled_start: datetime


class BookingCreateIn(BookingDraftIn):
    district: str
    address_line: str = Field(min_length=3, max_length=255)
    address_details: str = Field("", max_length=255)
    description: str = Field(min_length=10, max_length=2000)
    consultation_mode: Literal["on_site", "remote", ""] = ""


class FeesOut(Schema):
    base_amount: int | None
    customer_fee: int | None
    total_amount: int | None
    currency: str = "MAD"
    free_cancellation_hours: int | None = None


class EstimateOut(Schema):
    title: str
    duration_minutes: int
    scheduled_end: datetime
    on_quote: bool
    fees: FeesOut


class PartyOut(Schema):
    name: str
    phone: str | None = None
    slug: str | None = None
    avatar_url: str | None = None


class EventOut(Schema):
    from_status: str
    to_status: str
    note: str
    created_at: datetime


class QuoteOut(Schema):
    id: int
    title: str
    description: str
    amount: int
    estimated_duration_minutes: int
    valid_until: datetime
    status: str
    booking_reference: str | None
    fees: FeesOut


class ProviderEarningOut(Schema):
    commission: int
    net: int
    status: str | None


class BookingListOut(Schema):
    reference: str
    kind: str
    status: str
    title: str
    category: CategoryOut
    scheduled_start: datetime
    scheduled_end: datetime
    district: DistrictOut
    counterpart: PartyOut
    total_amount: int | None
    expires_at: datetime | None
    created_at: datetime


class BookingDetailOut(BookingListOut):
    viewer_role: Literal["customer", "provider", "staff"]
    pricing_unit: str
    quantity: int
    consultation_mode: str
    address_line: str | None
    address_details: str | None
    description: str
    provider_note: str
    fees: FeesOut
    provider_earning: ProviderEarningOut | None
    payment_status: str | None
    cancellation_reason: str
    completed_at: datetime | None
    release_at: datetime | None
    consultation_reference: str | None
    follow_up_references: list[str]
    quotes: list[QuoteOut]
    events: list[EventOut]
    review_id: int | None
    dispute_id: int | None
    conversation_id: int | None
    actions: list[str]


class AcceptIn(Schema):
    amount: int | None = Field(None, gt=0, le=10_000_000, description="Required for 'on quote' requests")
    note: str = Field("", max_length=2000)


class CompleteIn(Schema):
    note: str = Field("", max_length=2000)


class QuoteIn(Schema):
    title: str = Field(min_length=3, max_length=160)
    description: str = Field("", max_length=2000)
    amount: int = Field(gt=0, le=10_000_000)
    estimated_duration_minutes: int = Field(60, ge=15, le=12 * 60)
    service_id: int | None = None
    valid_days: int = Field(7, ge=1, le=30)


class QuoteAcceptIn(Schema):
    scheduled_start: datetime


class PayIn(Schema):
    gateway: str | None = None


class CheckoutOut(Schema):
    payment_reference: str
    checkout_url: str
    total_amount: int
    expires_in: int
