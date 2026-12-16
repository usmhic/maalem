"""End-to-end booking, payment, completion, review and payout workflows."""

from datetime import timedelta

import pytest
from conftest import Api, booking_payload, error_code, next_slot, ok
from django.core import mail
from django.utils import timezone

from maalem.bookings.models import Booking
from maalem.bookings.services import expire_stale_bookings
from maalem.payments.models import Earning, Payment
from maalem.payments.services import release_due_earnings


def pay(api: Api, reference: str, outcome: str = "success") -> dict:
    checkout = ok(api.post(f"/bookings/{reference}/pay", {}))
    path = checkout["checkout_url"].split("localhost:8000", 1)[1]
    page = api.client.get(path)
    assert page.status_code == 200 and b"Simuler" in page.content
    token = path.strip("/").split("/")[-1]
    response = api.client.post(f"/pay/sandbox/{token}/", {"outcome": outcome})
    assert response.status_code == 302
    assert response["Location"].endswith(
        f"/bookings/{reference}?payment={'success' if outcome == 'success' else 'failed'}"
    )
    return checkout


def move_to_now(reference: str) -> None:
    """Pretend the appointment is now, so the professional can start it."""
    start = timezone.now() + timedelta(minutes=30)
    Booking.objects.filter(reference=reference).update(
        scheduled_start=start, scheduled_end=start + timedelta(hours=1)
    )


def test_full_service_booking_lifecycle(
    customer, provider, staff, django_capture_on_commit_callbacks
) -> None:
    client, pro = Api(customer), Api(provider.user)

    estimate = ok(client.post("/bookings/estimate", booking_payload(provider)))
    assert estimate["fees"] == {
        "base_amount": 40000,
        "customer_fee": 2000,  # 5 %
        "total_amount": 42000,
        "currency": "MAD",
        "free_cancellation_hours": 24,
    }

    # Email/push delivery is queued after the transaction commits.
    with django_capture_on_commit_callbacks(execute=True):
        booking = ok(client.post("/bookings", booking_payload(provider)), 201)
    ref = booking["reference"]
    assert booking["status"] == "pending" and booking["actions"] == ["cancel"]
    assert booking["fees"]["total_amount"] == 42000
    assert provider.user.notifications.filter(kind="booking_requested").exists()
    assert [m.to for m in mail.outbox if "Nouvelle demande" in m.subject] == [[provider.user.email]]

    # Same slot cannot be taken twice.
    assert error_code(client.post("/bookings", booking_payload(provider)), 409) == "slot_unavailable"

    pro_view = ok(pro.get(f"/pro/bookings/{ref}"))
    assert pro_view["address_line"] is None  # hidden until accepted
    assert pro_view["counterpart"]["phone"] is None
    assert pro_view["provider_earning"] == {"commission": 4000, "net": 36000, "status": None}
    assert set(pro_view["actions"]) == {"accept", "decline"}

    accepted = ok(pro.post(f"/pro/bookings/{ref}/accept", {"note": "Je viens avec les pièces."}))
    assert accepted["status"] == "awaiting_payment"
    assert ok(client.get(f"/bookings/{ref}"))["actions"] == ["cancel", "pay"]

    pay(client, ref)
    confirmed = ok(client.get(f"/bookings/{ref}"))
    assert confirmed["status"] == "confirmed" and confirmed["payment_status"] == "succeeded"
    assert confirmed["counterpart"]["phone"] == "+212698765432"
    earning = Earning.objects.get(booking__reference=ref)
    assert (earning.status, earning.amount) == ("held", 36000)

    assert error_code(pro.post(f"/pro/bookings/{ref}/start"), 400) == "too_early"
    move_to_now(ref)
    ok(pro.post(f"/pro/bookings/{ref}/start"))
    done = ok(pro.post(f"/pro/bookings/{ref}/complete", {"note": "Joint remplacé"}))
    assert done["status"] == "completed"
    assert "review" in ok(client.get(f"/bookings/{ref}"))["actions"]

    review = ok(client.post(f"/bookings/{ref}/review", {"rating": 5, "comment": "Rapide et propre"}), 201)
    assert review["rating"] == 5
    assert error_code(client.post(f"/bookings/{ref}/review", {"rating": 4}), 409) == "already_reviewed"
    provider.refresh_from_db()
    assert (provider.rating_count, float(provider.rating_avg), provider.completed_jobs) == (1, 5.0, 1)
    ok(pro.post(f"/pro/reviews/{review['id']}/reply", {"reply": "Merci !"}))
    public = ok(Api().get(f"/providers/{provider.slug}/reviews"))["items"][0]
    assert public["customer_name"] == "Amina C." and public["provider_reply"] == "Merci !"

    # Customer confirms: the earning becomes available immediately.
    ok(client.post(f"/bookings/{ref}/confirm-completion"))
    assert ok(pro.get("/pro/earnings/summary"))["available"] == 36000

    # Payouts: minimum is 100 MAD (default), met here.
    payout = ok(pro.post("/pro/payouts"), 201)
    assert payout["amount"] == 36000 and payout["rib_last4"] == "0000"
    assert error_code(pro.post("/pro/payouts"), 400) == "payout_below_minimum"
    ok(Api(staff).post(f"/staff/payouts/{payout['reference']}/paid", {"note": "Virement 123"}))
    assert ok(pro.get("/pro/earnings/summary"))["paid_out"] == 36000

    history = ok(client.get("/payments"))["items"]
    assert history[0]["total_amount"] == 42000 and history[0]["status"] == "succeeded"
    stats = ok(Api(staff).get("/staff/stats"))
    assert stats["platform_revenue_last_30_days"] == 2000 + 4000


def test_failed_payment_can_be_retried(customer, provider) -> None:
    client = Api(customer)
    ref = ok(client.post("/bookings", booking_payload(provider)), 201)["reference"]
    ok(Api(provider.user).post(f"/pro/bookings/{ref}/accept", {}))
    pay(client, ref, outcome="failure")
    assert ok(client.get(f"/bookings/{ref}"))["status"] == "awaiting_payment"
    assert customer.notifications.filter(kind="payment_failed").exists()
    pay(client, ref)
    assert ok(client.get(f"/bookings/{ref}"))["status"] == "confirmed"
    assert Payment.objects.filter(booking__reference=ref).count() == 2


def test_on_quote_request_needs_a_price(customer, provider) -> None:
    service = provider.services.get(pricing_unit="on_quote")
    client, pro = Api(customer), Api(provider.user)
    estimate = ok(client.post("/bookings/estimate", booking_payload(provider, service_id=service.pk)))
    assert estimate["on_quote"] is True and estimate["fees"]["total_amount"] is None
    ref = ok(client.post("/bookings", booking_payload(provider, service_id=service.pk)), 201)["reference"]
    assert error_code(pro.post(f"/pro/bookings/{ref}/accept", {}), 400) == "amount_required"
    accepted = ok(pro.post(f"/pro/bookings/{ref}/accept", {"amount": 150000}))
    assert accepted["fees"]["base_amount"] == 150000
    assert ok(client.get(f"/bookings/{ref}"))["fees"]["total_amount"] == 150000 + 7500


@pytest.mark.parametrize(
    ("days_ahead", "expected_refund", "expected_earning"),
    [(3, 42000, ("reversed", 36000)), (0, 32000, ("available", 8000))],
)
def test_customer_cancellation_refunds(
    customer, provider, days_ahead, expected_refund, expected_earning
) -> None:
    client = Api(customer)
    ref = ok(
        client.post("/bookings", booking_payload(provider, scheduled_start=next_slot(days=3).isoformat())),
        201,
    )["reference"]
    ok(Api(provider.user).post(f"/pro/bookings/{ref}/accept", {}))
    pay(client, ref)
    if days_ahead == 0:
        move_to_now(ref)  # late cancellation
    cancelled = ok(client.post(f"/bookings/{ref}/cancel", {"reason": "Imprévu"}))
    assert cancelled["status"] == "cancelled"
    payment = Payment.objects.get(booking__reference=ref)
    assert payment.refunded_amount == expected_refund
    earning = Earning.objects.get(booking__reference=ref)
    assert (earning.status, earning.amount) == expected_earning
    assert provider.user.notifications.filter(kind="booking_cancelled").exists()


def test_provider_cancellation_refunds_everything(customer, provider) -> None:
    client = Api(customer)
    ref = ok(client.post("/bookings", booking_payload(provider)), 201)["reference"]
    ok(Api(provider.user).post(f"/pro/bookings/{ref}/accept", {}))
    pay(client, ref)
    move_to_now(ref)
    ok(Api(provider.user).post(f"/bookings/{ref}/cancel", {"reason": "Malade"}))
    assert Payment.objects.get(booking__reference=ref).status == "refunded"


def test_decline_and_expiry(customer, provider) -> None:
    client = Api(customer)
    first = ok(client.post("/bookings", booking_payload(provider)), 201)["reference"]
    declined = ok(Api(provider.user).post(f"/pro/bookings/{first}/decline", {"reason": "Complet"}))
    assert declined["status"] == "declined" and declined["actions"] == []

    second = ok(client.post("/bookings", booking_payload(provider)), 201)["reference"]
    assert expire_stale_bookings(now=timezone.now() + timedelta(hours=25)) == 1
    assert Booking.objects.get(reference=second).status == "expired"
    assert customer.notifications.filter(kind="booking_expired").exists()


def test_held_earnings_released_after_dispute_window(customer, provider) -> None:
    client = Api(customer)
    ref = ok(client.post("/bookings", booking_payload(provider)), 201)["reference"]
    ok(Api(provider.user).post(f"/pro/bookings/{ref}/accept", {}))
    pay(client, ref)
    move_to_now(ref)
    ok(Api(provider.user).post(f"/pro/bookings/{ref}/complete", {}))
    assert release_due_earnings() == 0
    assert release_due_earnings(now=timezone.now() + timedelta(hours=49)) == 1
    assert Earning.objects.get(booking__reference=ref).status == "available"


def test_free_consultation_then_quote(customer, provider) -> None:
    provider.consultation_price = 0
    provider.save()
    client, pro = Api(customer), Api(provider.user)
    consultation = ok(
        client.post(
            "/bookings", booking_payload(provider, kind="consultation", service_id=None, category="plomberie")
        ),
        201,
    )
    ref = consultation["reference"]
    assert consultation["title"].startswith("Consultation") and consultation["fees"]["total_amount"] == 0
    confirmed = ok(pro.post(f"/pro/bookings/{ref}/accept", {}))
    assert confirmed["status"] == "confirmed"  # free: no payment step
    assert "send_quote" in confirmed["actions"]

    quote = ok(
        pro.post(f"/pro/bookings/{ref}/quotes", {"title": "Remplacement colonne", "amount": 200000}), 201
    )
    assert quote["fees"]["total_amount"] == 200000 + 10000
    assert customer.notifications.filter(kind="quote_received").exists()

    follow_up = ok(
        client.post(f"/quotes/{quote['id']}/accept", {"scheduled_start": next_slot(days=4).isoformat()})
    )
    assert follow_up["status"] == "awaiting_payment"
    assert follow_up["consultation_reference"] == ref
    assert follow_up["fees"]["total_amount"] == 210000
    assert ok(client.get(f"/bookings/{ref}"))["follow_up_references"] == [follow_up["reference"]]
    assert error_code(
        client.post(f"/quotes/{quote['id']}/accept", {"scheduled_start": next_slot(days=5).isoformat()}), 409
    ) == ("invalid_state")


def test_paid_consultation_uses_consultation_fees(customer, provider) -> None:
    client = Api(customer)
    payload = booking_payload(provider, kind="consultation", service_id=None, category="plomberie")
    estimate = ok(client.post("/bookings/estimate", payload))
    assert estimate["fees"]["base_amount"] == 5000 and estimate["fees"]["customer_fee"] == 300
    assert estimate["duration_minutes"] == 30


def test_booking_rules(customer, provider, make_user) -> None:
    client = Api(customer)
    assert (
        error_code(client.post("/bookings", booking_payload(provider, district="nowhere")), 400)
        == "unknown_district"
    )
    too_soon = (timezone.now() + timedelta(minutes=20)).isoformat()
    assert (
        error_code(client.post("/bookings", booking_payload(provider, scheduled_start=too_soon)), 409)
        == "slot_unavailable"
    )
    assert (
        error_code(Api(provider.user).post("/bookings", booking_payload(provider)), 400)
        == "cannot_book_yourself"
    )
    provider.districts.set(provider.city.districts.filter(slug="iberia"))
    assert error_code(client.post("/bookings", booking_payload(provider)), 400) == "district_not_served"


def test_privacy_between_users(customer, provider, make_user) -> None:
    ref = ok(Api(customer).post("/bookings", booking_payload(provider)), 201)["reference"]
    stranger = Api(make_user("Stranger"))
    assert error_code(stranger.get(f"/bookings/{ref}"), 404) == "not_found"
    assert error_code(stranger.post(f"/bookings/{ref}/cancel", {}), 404) == "not_found"
    assert error_code(stranger.get("/staff/stats"), 403) == "forbidden"
    lists = ok(Api(customer).get("/bookings", {"scope": "active"}))
    assert lists["count"] == 1 and lists["items"][0]["counterpart"]["slug"] == provider.slug
    assert ok(Api(provider.user).get("/pro/bookings"))["count"] == 1
