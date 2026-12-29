"""The back office: who can do what, and what each action changes."""

import pytest
from conftest import Api, booking_payload, error_code, ok
from django.core import mail

from maalem.backoffice.models import StaffAction
from maalem.bookings import services as bookings
from maalem.bookings.models import Booking
from maalem.geo.models import City
from maalem.payments.models import EarningStatus, Refund, RefundStatus
from maalem.reviews.services import create_review


@pytest.fixture
def admin(make_user):
    return make_user("Admin", is_staff=True, is_superuser=True)


@pytest.fixture
def booked(customer, provider) -> str:
    return str(ok(Api(customer).post("/bookings", booking_payload(provider)), 201)["reference"])


def paid(customer, provider, reference: str) -> Booking:
    """Accept a booking and pay for it with the test gateway."""
    from maalem.payments import services as payments

    booking = Booking.objects.get(reference=reference)
    booking = bookings.accept_booking(booking, provider.user)
    payment = payments.start_payment(booking, customer, "sandbox")
    payments.mark_payment_succeeded(payment.reference, "tx", {})
    booking.refresh_from_db()
    return booking


def actions() -> list[str]:
    return list(StaffAction.objects.order_by("pk").values_list("action", flat=True))


STAFF_PAGES = [
    "/staff/stats",
    "/staff/trend",
    "/staff/activity",
    "/staff/users",
    "/staff/providers",
    "/staff/bookings",
    "/staff/disputes",
    "/staff/payouts",
    "/staff/refunds",
    "/staff/reviews",
    "/staff/cities",
    "/staff/categories",
    "/staff/fees",
]


@pytest.mark.parametrize("path", STAFF_PAGES)
def test_the_back_office_is_for_staff_only(path, customer, staff) -> None:
    assert error_code(Api().get(path), 401) == "not_authenticated"
    assert error_code(Api(customer).get(path), 403) == "forbidden"
    ok(Api(staff).get(path))


def test_suspending_an_account_signs_it_out_and_tells_it(
    customer, staff, django_capture_on_commit_callbacks
) -> None:
    api = Api(staff)
    login = {"email": customer.email, "password": "Str0ng-pass!"}
    session = ok(Api().post("/auth/login", login))
    bearer = {"HTTP_AUTHORIZATION": f"Bearer {session['access_token']}"}
    ok(Api().get("/me", **bearer))

    with django_capture_on_commit_callbacks(execute=True):
        body = ok(api.post(f"/staff/users/{customer.pk}/suspend", {"note": "Faux profils."}))
    assert body["is_active"] is False
    assert "Faux profils." in mail.outbox[-1].body
    assert error_code(Api().get("/me", **bearer), 401) == "not_authenticated"
    refresh = {"refresh_token": session["refresh_token"]}
    assert error_code(Api().post("/auth/refresh", refresh), 401) == "invalid_refresh_token"
    assert error_code(Api().post("/auth/login", login), 403) == "account_suspended"
    # Someone who does not know the password learns nothing.
    wrong = {**login, "password": "nope"}
    assert error_code(Api().post("/auth/login", wrong), 401) == "invalid_credentials"
    assert [u["id"] for u in ok(api.get("/staff/users", {"state": "suspended"}))["items"]] == [customer.pk]

    assert ok(api.post(f"/staff/users/{customer.pk}/restore"))["is_active"] is True
    ok(Api().post("/auth/login", login))
    assert actions() == ["user.suspend", "user.restore"]


def test_a_suspended_professional_disappears(customer, provider, staff) -> None:
    ok(Api(staff).post(f"/staff/users/{provider.user_id}/suspend"))
    assert ok(Api().get("/providers"))["count"] == 0
    refused = Api(customer).post("/bookings", booking_payload(provider))
    assert refused.status_code in (400, 404)


def test_only_administrators_choose_the_staff(customer, staff, admin) -> None:
    path = f"/staff/users/{customer.pk}/staff?is_staff=true"
    assert error_code(Api(staff).post(path), 403) == "forbidden"
    assert "staff" in ok(Api(admin).post(path))["roles"]
    # Staff cannot act on each other, and nobody on themselves.
    assert error_code(Api(staff).post(f"/staff/users/{customer.pk}/suspend"), 403) == "forbidden"
    assert error_code(Api(admin).post(f"/staff/users/{admin.pk}/suspend"), 409) == "own_account"
    itself = f"/staff/users/{admin.pk}/staff?is_staff=false"
    assert error_code(Api(admin).post(itself), 409) == "own_account"
    assert "staff" not in ok(Api(admin).post(path.replace("true", "false")))["roles"]
    assert "admin" in ok(Api(admin).get("/me"))["roles"]


def test_finding_accounts(customer, provider, staff) -> None:
    api = Api(staff)

    def names(**filters: str) -> list[str]:
        return sorted(u["full_name"] for u in ok(api.get("/staff/users", filters))["items"])

    assert names() == ["Amina Customer", "Staff", "Youssef Pro"]
    assert names(role="customer") == ["Amina Customer"]
    assert names(role="provider") == ["Youssef Pro"]
    assert names(role="staff") == ["Staff"]
    assert names(q="plomberie") == ["Youssef Pro"]
    assert names(q="+212 698") == ["Youssef Pro"]
    ok(Api(customer).delete("/me"))
    assert names() == ["Staff", "Youssef Pro"]  # a deleted account is nobody any more


def test_a_rejected_professional_corrects_and_sends_again(provider, staff) -> None:
    api, pro = Api(staff), Api(provider.user)
    path = f"/staff/providers/{provider.slug}/status?status=rejected"
    ok(api.post(path, {"note": "Ajoutez une photo."}))
    texts = [n["body"] for n in ok(pro.get("/notifications"))["items"]]
    assert any("Ajoutez une photo." in text for text in texts)
    assert ok(pro.post("/pro/profile/submit"))["status"] == "pending"
    assert error_code(pro.post("/pro/profile/submit"), 409) == "invalid_state"
    assert ok(api.get("/staff/providers", {"q": "youssef"}))["count"] == 1
    assert ok(api.get("/staff/providers", {"status": "all", "q": "nobody"}))["count"] == 0
    ok(api.post(f"/staff/providers/{provider.slug}/approve"))
    ok(api.post(f"/staff/providers/{provider.slug}/verify"))
    assert actions() == ["provider.rejected", "provider.approve", "provider.verify"]


def test_staff_cancel_a_paid_booking_and_everything_goes_back(customer, provider, staff, booked) -> None:
    booking = paid(customer, provider, booked)
    api = Api(staff)
    detail = ok(api.get(f"/staff/bookings/{booked}"))
    assert detail["can_cancel"] is True
    assert detail["customer"]["email"] == customer.email
    assert detail["professional"]["phone"] == provider.user.phone
    assert error_code(Api(customer).get(f"/staff/bookings/{booked}"), 403) == "forbidden"

    detail = ok(api.post(f"/staff/bookings/{booked}/cancel", {"reason": "Artisan indisponible"}))
    assert (detail["status"], detail["can_cancel"]) == ("cancelled", False)
    [payment] = detail["payments"]
    assert payment["refunded_amount"] == payment["total_amount"] > 0
    booking.refresh_from_db()
    assert booking.earning.status == EarningStatus.REVERSED
    for user in (customer, provider.user):
        kinds = [n["kind"] for n in ok(Api(user).get("/notifications"))["items"]]
        assert "booking_cancelled" in kinds
    assert error_code(api.post(f"/staff/bookings/{booked}/cancel", {}), 409) == "invalid_state"


def test_finding_bookings(customer, provider, staff, booked) -> None:
    api = Api(staff)
    for q in (booked.lower(), "amina", "youssef", "fuite"):
        assert [b["reference"] for b in ok(api.get("/staff/bookings", {"q": q}))["items"]] == [booked]
    assert ok(api.get("/staff/bookings", {"status": "completed"}))["count"] == 0
    assert ok(api.get("/staff/bookings", {"status": "pending"}))["count"] == 1


def test_refunds_made_by_hand(customer, provider, staff, booked) -> None:
    booking = paid(customer, provider, booked)
    refund = Refund.objects.create(
        payment=booking.payments.get(), amount=1000, reason="Geste", status=RefundStatus.MANUAL_REQUIRED
    )
    api = Api(staff)
    assert ok(api.get("/staff/stats"))["refunds_to_process"] == 1
    assert [r["booking_reference"] for r in ok(api.get("/staff/refunds"))["items"]] == [booked]
    done = ok(api.post(f"/staff/refunds/{refund.pk}/done", {"note": "VIR-88"}))
    assert (done["status"], done["gateway_reference"]) == ("succeeded", "VIR-88")
    assert error_code(api.post(f"/staff/refunds/{refund.pk}/done"), 409) == "invalid_state"
    assert ok(api.get("/staff/refunds"))["count"] == 0


def test_hiding_a_review_changes_the_rating(customer, provider, staff, booked) -> None:
    booking = paid(customer, provider, booked)
    Booking.objects.filter(pk=booking.pk).update(status="completed")
    booking.refresh_from_db()
    review = create_review(booking, customer, 1, "Insultes")
    api = Api(staff)
    assert [r["id"] for r in ok(api.get("/staff/reviews", {"max_rating": 2}))["items"]] == [review.pk]
    ok(api.post(f"/staff/reviews/{review.pk}/publish?published=false"))
    assert ok(api.get("/staff/reviews", {"published": True}))["count"] == 0
    assert ok(api.get("/staff/reviews", {"q": "insultes"}))["items"][0]["is_published"] is False
    provider.refresh_from_db()
    assert provider.rating_count == 0


def test_the_figures_of_each_day(customer, provider, staff, booked) -> None:
    paid(customer, provider, booked)
    days = ok(Api(staff).get("/staff/trend", {"days": 7}))
    assert len(days) == 7
    today = days[-1]
    assert (today["bookings"], today["accounts"]) == (1, 3)
    # 400 MAD, 5% on top for the customer, and 10% off for the professional.
    assert (today["gross_volume"], today["platform_revenue"]) == (42000, 6000)
    assert sum(d["bookings"] for d in days[:-1]) == 0
    assert error_code(Api(staff).get("/staff/trend", {"days": 1000}), 422) == "validation_error"


def test_opening_a_city(staff, admin) -> None:
    api = Api(admin)
    new = {"name_fr": "Tétouan", "name_ar": "تطوان"}
    assert error_code(Api(staff).post("/staff/cities", new), 403) == "forbidden"
    city = ok(api.post("/staff/cities", new), 201)
    assert (city["slug"], city["is_active"], city["timezone"]) == ("tetouan", False, "Africa/Casablanca")
    assert error_code(api.post("/staff/cities", new), 409) == "already_exists"
    opening = {"is_active": True}
    assert error_code(api.patch("/staff/cities/tetouan", opening), 400) == "city_without_district"
    city = ok(api.post("/staff/cities/tetouan/districts", {"name_fr": "Médina", "name_ar": "المدينة"}), 201)
    ok(api.patch("/staff/cities/tetouan", opening))
    assert "tetouan" in [c["slug"] for c in ok(Api().get("/cities"))]
    # An open city keeps a district.
    [district] = city["district_list"]
    path = f"/staff/cities/tetouan/districts/{district['id']}"
    assert error_code(api.patch(path, {"is_active": False}), 400) == "city_without_district"
    assert ok(api.patch(path, {"name_en": "Old town"}))["district_list"][0]["name_en"] == "Old town"
    ok(api.patch("/staff/cities/tetouan", {"is_active": False}))
    assert not City.objects.get(slug="tetouan").is_active
    assert error_code(api.post("/staff/cities", {**new, "timezone": "Mars/Base"}), 422) == "validation_error"
    assert actions() == ["city.add", "district.add", "city.open", "district.edit", "city.close"]


def test_categories(staff, admin) -> None:
    api = Api(admin)
    new = {"name_fr": "Ramonage", "name_ar": "تنظيف المداخن", "icon": "cleaning"}
    assert error_code(Api(staff).post("/staff/categories", new), 403) == "forbidden"
    assert ok(api.post("/staff/categories", new), 201)["slug"] == "ramonage"
    assert "ramonage" in [c["slug"] for c in ok(Api().get("/categories"))]
    changed = ok(api.patch("/staff/categories/ramonage", {"is_active": False, "name_en": "Chimneys"}))
    assert (changed["name_en"], changed["name_fr"]) == ("Chimneys", "Ramonage")
    assert "ramonage" not in [c["slug"] for c in ok(Api().get("/categories"))]
    assert "ramonage" in [c["slug"] for c in ok(Api(staff).get("/staff/categories"))]


def test_fees_change_future_payments_only(customer, provider, staff, admin, booked) -> None:
    booking = paid(customer, provider, booked)
    api = Api(admin)
    policy = {
        "name": "Plomberie à Tanger",
        "city": "tanger",
        "category": "plomberie",
        "customer_fee_percent": "2.50",
        "provider_commission_percent": 0,
    }
    assert error_code(Api(staff).post("/staff/fees", policy), 403) == "forbidden"
    added = ok(api.post("/staff/fees", policy), 201)
    assert (added["customer_fee_percent"], added["city"]) == ("2.50", "tanger")
    draft = {k: booking_payload(provider)[k] for k in ("provider", "kind", "service_id", "scheduled_start")}
    assert ok(Api(customer).post("/bookings/estimate", draft))["fees"]["customer_fee"] == 1000
    assert ok(Api(customer).get(f"/bookings/{booking.reference}"))["fees"]["customer_fee"] == 2000

    off = ok(api.put(f"/staff/fees/{added['id']}", {**policy, "is_active": False}))
    assert (off["is_active"], off["valid_from"]) == (False, added["valid_from"])
    assert ok(Api(customer).post("/bookings/estimate", draft))["fees"]["customer_fee"] == 2000
    backwards = {**policy, "customer_fee_min": 500, "customer_fee_max": 100}
    assert error_code(api.post("/staff/fees", backwards), 400) == "invalid_fee_policy"
    assert error_code(api.post("/staff/fees", {**policy, "city": "atlantis"}), 400) == "unknown_city"
    assert actions() == ["fee.add", "fee.edit"]
