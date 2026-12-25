from decimal import Decimal

import pytest
from conftest import Api, error_code

from maalem.catalog.models import ServiceCategory
from maalem.core.money import format_mad, percent_of
from maalem.core.phone import normalize_moroccan_phone
from maalem.payments.fees import compute_fees, select_policy
from maalem.payments.gateways.cmi import CmiGateway, compute_hash
from maalem.payments.models import FeePolicy


@pytest.mark.parametrize(
    ("raw", "expected"),
    [
        ("0612345678", "+212612345678"),
        ("06 12 34 56 78", "+212612345678"),
        ("+212 7 12 34 56 78", "+212712345678"),
        ("00212539123456", "+212539123456"),
    ],
)
def test_phone_normalisation(raw: str, expected: str) -> None:
    assert normalize_moroccan_phone(raw) == expected


@pytest.mark.parametrize("raw", ["", "12345", "0812345678", "+33612345678"])
def test_phone_rejects_invalid(raw: str) -> None:
    with pytest.raises(ValueError, match="Moroccan"):
        normalize_moroccan_phone(raw)


def test_money_helpers() -> None:
    assert percent_of(10000, Decimal("5")) == 500
    assert percent_of(333, Decimal("10")) == 33
    assert percent_of(335, Decimal("10")) == 34  # half-up
    assert format_mad(125050) == "1\u202f250,50 MAD"  # narrow no-break space, French style
    assert format_mad(-500) == "-5,00 MAD"


def test_default_policies_from_migration() -> None:
    standard = select_policy(city_id=None, category_id=None, booking_kind="service")
    consultation = select_policy(city_id=None, category_id=None, booking_kind="consultation")
    assert standard is not None and standard.name == "Standard"
    assert consultation is not None and consultation.name == "Consultations"


def test_fee_computation_with_bounds() -> None:
    policy = FeePolicy(
        name="t",
        customer_fee_percent=Decimal(5),
        customer_fee_min=500,
        customer_fee_max=10000,
        provider_commission_percent=Decimal(10),
    )
    small = compute_fees(4000, policy)
    assert (small.customer_fee, small.total_amount) == (500, 4500)  # minimum applies
    assert (small.provider_commission, small.provider_net) == (400, 3600)
    large = compute_fees(1_000_000, policy)
    assert large.customer_fee == 10000  # capped
    assert large.platform_revenue == 10000 + 100000
    assert compute_fees(0, policy).total_amount == 0


@pytest.mark.django_db
def test_most_specific_policy_wins(tangier) -> None:
    category = ServiceCategory.objects.get(slug="climatisation")
    FeePolicy.objects.create(name="city", city=tangier, priority=10)
    specific = FeePolicy.objects.create(name="city+category", city=tangier, category=category)
    chosen = select_policy(city_id=tangier.pk, category_id=category.pk, booking_kind="service")
    assert chosen == specific
    other = select_policy(city_id=tangier.pk, category_id=None, booking_kind="service")
    assert other is not None and other.name == "city"


def test_cmi_hash_round_trip(settings) -> None:
    settings.CMI_STORE_KEY = "TEST|KEY\\1"
    params = {
        "oid": "PAY1",
        "amount": "100.00",
        "ProcReturnCode": "00",
        "Response": "Approved",
        "TransId": "T1",
    }
    signed = {**params, "HASH": compute_hash(params, settings.CMI_STORE_KEY)}
    result = CmiGateway().parse_callback(signed)
    assert result.verified and result.success and result.response_body == "ACTION=POSTAUTH"
    tampered = {**signed, "amount": "1.00"}
    assert not CmiGateway().parse_callback(tampered).verified


def test_every_notification_is_translated() -> None:
    from maalem.core.i18n import SUPPORTED_LANGUAGES, normalize_language
    from maalem.notifications.services import render
    from maalem.notifications.templates import TEMPLATES, WHAT

    for kind, texts in TEMPLATES.items():
        assert set(texts) == set(SUPPORTED_LANGUAGES), kind
    for texts in WHAT.values():
        assert set(texts) == set(SUPPORTED_LANGUAGES)
    assert normalize_language("es-MX") == "es" and normalize_language("en") == "en"
    assert normalize_language("zh") == "fr" and normalize_language(None) == "fr"
    title, body = render(
        "booking_requested", "es", {"customer": "Amina", "what": WHAT["service"], "date": "1/2"}
    )
    assert title == "Nueva solicitud" and body == "Amina solicita un servicio el 1/2."


def test_values_the_database_cannot_hold_are_client_errors(provider) -> None:
    api = Api()
    assert error_code(api.get("/providers", {"page": 2**62}), 422) == "invalid_value"
    assert error_code(api.get("/providers", {"q": "fuite\x00"}), 422) == "invalid_value"
