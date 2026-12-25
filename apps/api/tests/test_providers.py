from datetime import time, timedelta
from io import BytesIO

from conftest import Api, error_code, next_slot, ok
from django.core.files.uploadedfile import SimpleUploadedFile
from django.utils import timezone
from PIL import Image

from maalem.providers.availability import available_slots, is_slot_available
from maalem.providers.models import ProviderStatus, TimeOff

PROFILE = {
    "display_name": "Karim Électricité",
    "headline": "Électricien",
    "categories": ["electricite", "climatisation"],
    "districts": ["iberia", "malabata"],
    "consultation_price": 5000,
}


def test_become_professional_and_get_approved(make_user, staff) -> None:
    pro = make_user("Karim")
    api = Api(pro)
    profile = ok(api.post("/pro/profile", PROFILE), 201)
    assert profile["status"] == "pending"
    assert profile["slug"] == "karim-electricite"
    assert error_code(api.post("/pro/profile", PROFILE), 409) == "profile_exists"

    # Pending profiles are not public.
    assert ok(Api().get("/providers"))["count"] == 0
    assert error_code(Api().get("/providers/karim-electricite"), 404) == "not_found"

    # Only staff can approve.
    assert error_code(api.post("/staff/providers/karim-electricite/approve"), 403) == "forbidden"
    pending = ok(Api(staff).get("/staff/providers", {"status": "pending"}))
    assert [p["slug"] for p in pending["items"]] == ["karim-electricite"]
    ok(Api(staff).post("/staff/providers/karim-electricite/approve"))
    assert pro.notifications.filter(kind="provider_approved").exists()

    me = ok(api.get("/me"))
    assert me["roles"] == ["customer", "provider"] and me["provider_status"] == "approved"
    assert ok(Api().get("/providers"))["count"] == 1


def test_professionals_work_in_any_city(make_user, staff) -> None:
    api = Api(make_user("Salma"))
    marrakech = {**PROFILE, "display_name": "Salma Ménage", "city": "marrakech", "districts": ["gueliz"]}
    assert (
        error_code(api.post("/pro/profile", {**marrakech, "districts": ["malabata"]}), 400)
        == "unknown_district"
    )
    profile = ok(api.post("/pro/profile", marrakech), 201)
    assert profile["city"]["slug"] == "marrakech" and profile["city"]["country"] == "MA"
    ok(Api(staff).post(f"/staff/providers/{profile['slug']}/approve"))
    assert ok(Api().get("/providers", {"city": "marrakech"}))["count"] == 1
    assert ok(Api().get("/providers", {"city": "tanger"}))["count"] == 0
    assert (
        error_code(Api(make_user("Lost")).post("/pro/profile", {**PROFILE, "city": "atlantis"}), 400)
        == "unknown_city"
    )


def test_profile_rules(make_user) -> None:
    api = Api(make_user("Pro"))
    too_expensive = {**PROFILE, "consultation_price": 50000}
    assert error_code(api.post("/pro/profile", too_expensive), 400) == "consultation_price_too_high"
    assert (
        error_code(api.post("/pro/profile", {**PROFILE, "categories": ["nope"]}), 400) == "unknown_category"
    )
    ok(api.post("/pro/profile", PROFILE), 201)
    assert error_code(api.patch("/pro/profile", {"payout_rib": "123"}), 400) == "invalid_rib"
    updated = ok(
        api.patch(
            "/pro/profile", {"payout_rib": "0123 4567 8901 2345 6789 0123", "payout_account_holder": "K"}
        )
    )
    assert updated["payout_rib_last4"] == "0123"
    # null means "leave it as it is" for every field.
    kept = ok(api.patch("/pro/profile", {"districts": None, "headline": None, "categories": None}))
    assert kept["districts"] == updated["districts"] and kept["categories"] == updated["categories"]


def test_customer_without_profile_cannot_use_pro_endpoints(customer) -> None:
    assert error_code(Api(customer).get("/pro/dashboard"), 403) == "provider_profile_required"


def test_service_management(provider) -> None:
    api = Api(provider.user)
    created = ok(
        api.post(
            "/pro/services",
            {"category": "plomberie", "title": "Chauffe-eau", "pricing_unit": "fixed", "price_amount": 30000},
        ),
        201,
    )
    assert (
        error_code(
            api.post(
                "/pro/services", {"category": "plomberie", "title": "Sans prix", "pricing_unit": "hourly"}
            ),
            422,
        )
        == "validation_error"
    )
    assert (
        error_code(
            api.post(
                "/pro/services",
                {"category": "peinture", "title": "Pas ma catégorie", "pricing_unit": "on_quote"},
            ),
            400,
        )
        == "category_not_in_profile"
    )
    # null leaves a field that must have a value as it is.
    same = ok(api.patch(f"/pro/services/{created['id']}", {"title": None, "pricing_unit": None}))
    assert (same["title"], same["pricing_unit"]) == (created["title"], created["pricing_unit"])
    edited = ok(api.patch(f"/pro/services/{created['id']}", {"pricing_unit": "on_quote"}))
    assert edited["price_amount"] is None
    ok(api.delete(f"/pro/services/{created['id']}"))
    assert error_code(api.delete(f"/pro/services/{created['id']}"), 404) == "not_found"


def test_availability_management(provider) -> None:
    api = Api(provider.user)
    rules = [
        {"weekday": 0, "start_time": "09:00", "end_time": "12:00"},
        {"weekday": 0, "start_time": "14:00", "end_time": "18:00"},
    ]
    assert len(ok(api.put("/pro/availability", {"rules": rules}))) == 2
    overlapping = [
        {"weekday": 1, "start_time": "09:00", "end_time": "12:00"},
        {"weekday": 1, "start_time": "11:00", "end_time": "13:00"},
    ]
    assert error_code(api.put("/pro/availability", {"rules": overlapping}), 400) == "invalid_availability"
    start = next_slot(days=3)
    off = ok(
        api.post(
            "/pro/time-off",
            {"starts_at": start.isoformat(), "ends_at": (start + timedelta(hours=2)).isoformat()},
        ),
        201,
    )
    ok(api.delete(f"/pro/time-off/{off['id']}"))


def test_slot_computation(provider, fixed_service) -> None:
    start = next_slot(days=2, hour=10)
    day = start.date()
    slots = dict(available_slots(provider, day, 1, 60))[day]
    assert start in slots
    assert slots[0].hour == 8 and slots[-1].hour == 19  # 08:00 .. 19:00 for a one-hour job

    TimeOff.objects.create(provider=provider, starts_at=start, ends_at=start + timedelta(hours=1))
    assert not is_slot_available(provider, start, start + timedelta(hours=1))
    assert start not in dict(available_slots(provider, day, 1, 60))[day]
    # Outside working hours or too soon.
    assert not is_slot_available(provider, start.replace(hour=21), start.replace(hour=22))
    soon = timezone.now() + timedelta(minutes=30)
    assert not is_slot_available(provider, soon, soon + timedelta(hours=1))


def test_search_and_public_profile(provider, make_user, tangier) -> None:
    from maalem.catalog.models import ServiceCategory
    from maalem.providers.models import AvailabilityRule, ProviderProfile, ProviderService

    other_user = make_user("Painter")
    painter = ProviderProfile.objects.create(
        user=other_user,
        slug="peintre",
        display_name="Peintre Pro",
        city=tangier,
        status=ProviderStatus.APPROVED,
    )
    painting = ServiceCategory.objects.get(slug="peinture")
    painter.categories.set([painting])
    ProviderService.objects.create(
        provider=painter, category=painting, title="Peinture", pricing_unit="fixed", price_amount=90000
    )
    AvailabilityRule.objects.create(provider=painter, weekday=0, start_time=time(9), end_time=time(12))

    api = Api()
    assert ok(api.get("/providers", {"category": "plomberie"}))["count"] == 1
    assert ok(api.get("/providers", {"q": "fuite"}))["items"][0]["slug"] == "youssef-plomberie"
    by_price = ok(api.get("/providers", {"sort": "price"}))["items"]
    assert [p["starting_price"] for p in by_price] == [40000, 90000]
    assert ok(api.get("/providers", {"max_price": 50000}))["count"] == 1

    detail = ok(api.get("/providers/youssef-plomberie"))
    assert detail["starting_price"] == 40000
    assert len(detail["services"]) == 2
    slots = ok(
        api.get(
            "/providers/youssef-plomberie/availability",
            {"service_id": detail["services"][0]["id"], "days": 3},
        )
    )
    assert len(slots) == 3 and any(day["slots"] for day in slots)


def _png() -> SimpleUploadedFile:
    buffer = BytesIO()
    Image.new("RGB", (40, 30), "teal").save(buffer, format="PNG")
    return SimpleUploadedFile("work.png", buffer.getvalue(), content_type="image/png")


def test_portfolio_upload_sanitises_images(provider, settings, tmp_path) -> None:
    settings.MEDIA_ROOT = tmp_path
    api = Api(provider.user)
    item = ok(api.post("/pro/portfolio", {"image": _png(), "caption": "Salle de bain"}, files=True), 201)
    assert item["image_url"].endswith(".png")
    fake = SimpleUploadedFile("x.png", b"not an image", content_type="image/png")
    assert error_code(api.post("/pro/portfolio", {"image": fake}, files=True), 400) == "invalid_image"
    broken = api.post("/pro/portfolio", b"--", files=True, content_type="multipart/form-data")
    assert error_code(broken, 400) == "bad_request"
    ok(api.delete(f"/pro/portfolio/{item['id']}"))


def test_dashboard(provider) -> None:
    data = ok(Api(provider.user).get("/pro/dashboard"))
    assert data["status"] == "approved"
    assert data["profile_checklist"]["services"] is True
    assert data["profile_checklist"]["payout_account"] is True
