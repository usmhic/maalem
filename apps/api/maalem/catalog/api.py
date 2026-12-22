"""Public reference data: client configuration, cities, districts and service categories."""

from django.conf import settings
from django.http import HttpRequest
from ninja import Router, Schema

from maalem.core.errors import NotFound
from maalem.core.schemas import CategoryOut, CityOut, DistrictOut
from maalem.geo.models import City
from maalem.payments.gateways import enabled_gateways, gateway_label

from .models import ServiceCategory

router = Router(tags=["reference data"])


class GatewayOut(Schema):
    code: str
    label: str


class ConfigOut(Schema):
    currency: str
    languages: list[str]
    default_city: str
    payment_gateways: list[GatewayOut]
    booking_min_lead_minutes: int
    booking_max_advance_days: int
    payout_minimum_amount: int


@router.get("/config", response=ConfigOut, summary="Public client configuration")
def config(request: HttpRequest):
    """Settings clients need at start-up: currency, languages, default city, payment methods and
    booking limits.
    """
    return {
        "currency": settings.CURRENCY,
        "languages": [code for code, _ in settings.LANGUAGES],
        "default_city": settings.DEFAULT_CITY_SLUG,
        "payment_gateways": [{"code": c, "label": gateway_label(c)} for c in enabled_gateways()],
        "booking_min_lead_minutes": settings.BOOKING_MIN_LEAD_MINUTES,
        "booking_max_advance_days": settings.BOOKING_MAX_ADVANCE_DAYS,
        "payout_minimum_amount": settings.PAYOUT_MINIMUM_AMOUNT,
    }


@router.get("/cities", response=list[CityOut], summary="Cities where Maalem operates")
def cities(request: HttpRequest):
    """Cities where Maalem operates."""
    return City.objects.filter(is_active=True)


@router.get("/cities/{slug}/districts", response=list[DistrictOut], summary="Districts of a city")
def districts(request: HttpRequest, slug: str):
    """Districts of a city, used to choose where a job takes place."""
    city = City.objects.filter(slug=slug, is_active=True).first()
    if city is None:
        raise NotFound("Unknown city.")
    return city.districts.filter(is_active=True)


@router.get("/categories", response=list[CategoryOut], summary="Service categories")
def categories(request: HttpRequest):
    """Service categories, named in the request's language."""
    return ServiceCategory.objects.filter(is_active=True)
