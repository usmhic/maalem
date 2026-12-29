"""What the platform offers and on which terms: cities, districts, categories and fees. Staff can
read them, and administrators change them.
"""

from typing import Any

from django.db.models import Count, Q, QuerySet
from django.http import HttpRequest
from django.utils import timezone
from ninja import Router, Status

from maalem.catalog.models import ServiceCategory
from maalem.catalog.services import save_category
from maalem.core.auth import jwt_auth, require_admin, require_staff
from maalem.core.errors import ApiError, NotFound
from maalem.geo.models import City, District
from maalem.geo.services import save_city, save_district
from maalem.payments.models import FeePolicy
from maalem.payments.services import save_fee_policy
from maalem.providers.models import ProviderStatus

from .schemas import (
    CategoryIn,
    CategoryUpdateIn,
    CityIn,
    CityUpdateIn,
    DistrictUpdateIn,
    FeePolicyIn,
    FeePolicyOut,
    NamesIn,
    StaffCategoryOut,
    StaffCityDetailOut,
    StaffCityOut,
)
from .services import record

router = Router(tags=["back office"], auth=jwt_auth)

PROFESSIONALS = Count("providers", filter=Q(providers__status=ProviderStatus.APPROVED), distinct=True)


def _sent(payload: Any) -> dict[str, Any]:
    """The fields a client sent. Null leaves a field as it is."""
    return {k: v for k, v in payload.dict(exclude_unset=True).items() if v is not None}


# --- Cities and districts --------------------------------------------------------------------


def _cities() -> QuerySet[City]:
    return City.objects.prefetch_related("districts").annotate(professional_count=PROFESSIONALS)


def _city(slug: str) -> City:
    city = _cities().filter(slug=slug).first()
    if city is None:
        raise NotFound("Unknown city.")
    return city


@router.get("/cities", response=list[StaffCityOut], summary="Every city, open or not")
def list_cities(request: HttpRequest):
    """Every city, open to users or not, with how many professionals work there."""
    require_staff(request)
    return _cities()


@router.post("/cities", response={201: StaffCityDetailOut}, summary="Add a city")
def add_city(request: HttpRequest, payload: CityIn):
    """Add a city. It opens to users later, once it has a district."""
    admin = require_admin(request)
    city = save_city(City(), payload.dict())
    record(admin, "city.add", city.name_fr)
    return Status(201, _city(city.slug))


@router.get("/cities/{slug}", response=StaffCityDetailOut, summary="A city and its districts")
def get_city(request: HttpRequest, slug: str):
    """A city with its districts, open or not."""
    require_staff(request)
    return _city(slug)


@router.patch("/cities/{slug}", response=StaffCityDetailOut, summary="Open, close or change a city")
def update_city(request: HttpRequest, slug: str, payload: CityUpdateIn):
    """Open a city to users, close it, or change its names, place in the list or time zone."""
    admin = require_admin(request)
    city = _city(slug)
    was_open = city.is_active
    save_city(city, _sent(payload))
    action = "city.edit" if city.is_active == was_open else "city.open" if city.is_active else "city.close"
    record(admin, action, city.name_fr)
    return _city(slug)


@router.post("/cities/{slug}/districts", response={201: StaffCityDetailOut}, summary="Add a district")
def add_district(request: HttpRequest, slug: str, payload: NamesIn):
    """Add a district to a city, where customers can then ask for a visit."""
    admin = require_admin(request)
    city = _city(slug)
    district = save_district(District(city=city), payload.dict())
    record(admin, "district.add", f"{district.name_fr}, {city.name_fr}")
    return Status(201, _city(slug))


@router.patch(
    "/cities/{slug}/districts/{district_id}",
    response=StaffCityDetailOut,
    summary="Open, close or rename a district",
)
def update_district(request: HttpRequest, slug: str, district_id: int, payload: DistrictUpdateIn):
    """Open or close a district, or change its names."""
    admin = require_admin(request)
    city = _city(slug)
    district = city.districts.filter(pk=district_id).select_related("city").first()
    if district is None:
        raise NotFound("Unknown district.")
    save_district(district, _sent(payload))
    record(admin, "district.edit", f"{district.name_fr}, {city.name_fr}")
    return _city(slug)


# --- Categories ------------------------------------------------------------------------------


def _categories() -> QuerySet[ServiceCategory]:
    return ServiceCategory.objects.annotate(professional_count=PROFESSIONALS)


@router.get("/categories", response=list[StaffCategoryOut], summary="Every category, offered or not")
def list_categories(request: HttpRequest):
    """Every service category, offered or not, with how many professionals work in it."""
    require_staff(request)
    return _categories()


@router.post("/categories", response={201: StaffCategoryOut}, summary="Add a category")
def add_category(request: HttpRequest, payload: CategoryIn):
    """Add a service category. Professionals can choose it at once."""
    admin = require_admin(request)
    category = save_category(ServiceCategory(), payload.dict())
    record(admin, "category.add", category.name_fr)
    return Status(201, _categories().get(pk=category.pk))


@router.patch("/categories/{slug}", response=StaffCategoryOut, summary="Offer, close or change a category")
def update_category(request: HttpRequest, slug: str, payload: CategoryUpdateIn):
    """Offer a category, stop offering it, or change its texts, icon or highest consultation price."""
    admin = require_admin(request)
    category = _categories().filter(slug=slug).first()
    if category is None:
        raise NotFound("Unknown category.")
    save_category(category, _sent(payload))
    record(admin, "category.edit", category.name_fr)
    return category


# --- Fees ------------------------------------------------------------------------------------


def _fee_data(payload: FeePolicyIn) -> dict[str, Any]:
    data = payload.dict()
    for field, model in (("city", City), ("category", ServiceCategory)):
        slug = data[field]
        data[field] = model.objects.filter(slug=slug).first() if slug else None
        if slug and data[field] is None:
            raise ApiError(f"unknown_{field}", f"This {field} does not exist.")
    data["valid_from"] = data["valid_from"] or timezone.now()
    return data


@router.get("/fees", response=list[FeePolicyOut], summary="Fee policies")
def list_fees(request: HttpRequest):
    """Every fee policy. The most precise active one applies to a payment."""
    require_staff(request)
    return FeePolicy.objects.select_related("city", "category")


@router.post("/fees", response={201: FeePolicyOut}, summary="Add a fee policy")
def add_fee(request: HttpRequest, payload: FeePolicyIn):
    """Add a fee policy, which applies to payments from its start on."""
    admin = require_admin(request)
    policy = save_fee_policy(FeePolicy(), _fee_data(payload))
    record(admin, "fee.add", policy.name)
    return Status(201, policy)


@router.put("/fees/{policy_id}", response=FeePolicyOut, summary="Change a fee policy")
def update_fee(request: HttpRequest, policy_id: int, payload: FeePolicyIn):
    """Replace the terms of a fee policy. Payments already made keep the terms they had."""
    admin = require_admin(request)
    policy = FeePolicy.objects.filter(pk=policy_id).first()
    if policy is None:
        raise NotFound("Unknown fee policy.")
    data = _fee_data(payload)
    if payload.valid_from is None:
        data["valid_from"] = policy.valid_from
    save_fee_policy(policy, data)
    record(admin, "fee.edit", policy.name)
    return policy
