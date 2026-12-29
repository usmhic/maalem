from datetime import timedelta

from conftest import Api, booking_payload, error_code, ok
from django.test import Client
from django.utils import timezone
from test_booking_flow import move_to_now, pay

from maalem.bookings.models import Booking
from maalem.payments.gateways.cmi import compute_hash
from maalem.payments.models import Earning, Payment


def completed_booking(customer, provider) -> str:
    client = Api(customer)
    ref = ok(client.post("/bookings", booking_payload(provider)), 201)["reference"]
    ok(Api(provider.user).post(f"/pro/bookings/{ref}/accept", {}))
    pay(client, ref)
    move_to_now(ref)
    ok(Api(provider.user).post(f"/pro/bookings/{ref}/complete", {}))
    return ref


DESCRIPTION = "Le robinet fuit toujours après l'intervention."


def test_dispute_partial_refund(customer, provider, staff) -> None:
    ref = completed_booking(customer, provider)
    client = Api(customer)
    dispute = ok(
        client.post(f"/bookings/{ref}/dispute", {"reason": "poor_quality", "description": DESCRIPTION}), 201
    )
    assert dispute["status"] == "open" and dispute["opened_by_role"] == "customer"
    assert ok(client.get(f"/bookings/{ref}"))["status"] == "disputed"
    assert error_code(
        client.post(f"/bookings/{ref}/dispute", {"reason": "other", "description": DESCRIPTION}), 409
    ) == ("invalid_state")

    ok(Api(provider.user).post(f"/disputes/{dispute['id']}/messages", {"body": "J'ai changé le joint."}))
    staff_api = Api(staff)
    ok(staff_api.post(f"/disputes/{dispute['id']}/messages", {"body": "Nous examinons."}))
    assert ok(client.get(f"/disputes/{dispute['id']}"))["status"] == "under_review"
    roles = [
        ok(who.get(f"/disputes/{dispute['id']}"))["viewer_role"]
        for who in (client, Api(provider.user), staff_api)
    ]
    assert roles == ["customer", "provider", "staff"]
    assert [d["id"] for d in ok(staff_api.get("/staff/disputes"))] == [dispute["id"]]

    assert (
        error_code(
            staff_api.post(
                f"/staff/disputes/{dispute['id']}/resolve",
                {"resolution": "partial_refund", "refund_amount": 999999},
            ),
            400,
        )
        == "invalid_refund_amount"
    )
    resolved = ok(
        staff_api.post(
            f"/staff/disputes/{dispute['id']}/resolve",
            {"resolution": "partial_refund", "refund_amount": 10000, "note": "Geste commercial"},
        )
    )
    assert resolved["status"] == "resolved" and resolved["refund_amount"] == 10000
    assert Payment.objects.get(booking__reference=ref).refunded_amount == 10000
    earning = Earning.objects.get(booking__reference=ref)
    assert (earning.status, earning.amount) == ("available", 36000 - 10000)
    assert Booking.objects.get(reference=ref).status == "completed"
    assert customer.notifications.filter(kind="dispute_resolved").exists()


def test_dispute_full_refund_and_window(customer, provider, staff) -> None:
    ref = completed_booking(customer, provider)
    dispute = ok(
        Api(provider.user).post(
            f"/bookings/{ref}/dispute", {"reason": "customer_issue", "description": DESCRIPTION}
        ),
        201,
    )
    ok(Api(staff).post(f"/staff/disputes/{dispute['id']}/resolve", {"resolution": "full_refund"}))
    assert Booking.objects.get(reference=ref).status == "refunded"
    assert Earning.objects.get(booking__reference=ref).status == "reversed"

    late = completed_booking(customer, provider)
    Booking.objects.filter(reference=late).update(release_at=timezone.now() - timedelta(minutes=1))
    assert (
        error_code(
            Api(customer).post(f"/bookings/{late}/dispute", {"reason": "other", "description": DESCRIPTION}),
            400,
        )
        == "dispute_window_closed"
    )


def test_messaging(customer, provider, make_user) -> None:
    client, pro = Api(customer), Api(provider.user)
    conversation = ok(
        client.post(
            "/conversations", {"provider": provider.slug, "body": "Bonjour, êtes-vous dispo samedi ?"}
        ),
        201,
    )
    cid = conversation["id"]
    assert ok(pro.get("/conversations/unread-count")) == {"unread": 1}
    assert ok(pro.get("/conversations/unread-count", {"role": "provider"})) == {"unread": 1}
    assert ok(pro.get("/conversations/unread-count", {"role": "customer"})) == {"unread": 0}
    assert provider.user.notifications.filter(kind="message_received").exists()

    ok(pro.post(f"/conversations/{cid}/messages", {"body": "Oui, le matin."}), 201)
    messages = ok(client.get(f"/conversations/{cid}/messages"))
    assert [m["mine"] for m in messages] == [True, False]
    assert ok(client.get("/conversations"))[0]["unread_count"] == 1
    ok(client.post(f"/conversations/{cid}/read"))
    assert ok(client.get("/conversations/unread-count")) == {"unread": 0}

    assert error_code(Api(make_user("Other")).get(f"/conversations/{cid}/messages"), 404) == "not_found"
    assert (
        error_code(pro.post("/conversations", {"provider": provider.slug, "body": "moi"}), 400)
        == "cannot_message_yourself"
    )


def test_notifications(customer, provider) -> None:
    ok(Api(customer).post("/bookings", booking_payload(provider)), 201)
    pro = Api(provider.user)
    items = ok(pro.get("/notifications"))["items"]
    assert items[0]["kind"] == "booking_requested" and items[0]["data"]["path"].startswith("/pro/bookings/")
    ok(pro.post(f"/notifications/{items[0]['id']}/read"))
    assert ok(pro.get("/notifications/unread-count")) == {"unread": 0}
    ok(pro.post("/notifications/devices", {"platform": "android", "token": "device-token-123"}))
    assert provider.user.devices.count() == 1
    ok(pro.post("/notifications/devices/remove", {"token": "device-token-123"}))
    assert provider.user.devices.count() == 0


def test_arabic_notifications(make_user, provider) -> None:
    provider.user.preferred_language = "ar"
    provider.user.save()
    ok(Api(make_user("Client")).post("/bookings", booking_payload(provider)), 201)
    assert provider.user.notifications.get().title == "طلب جديد"


def test_cmi_callback(customer, provider, settings) -> None:
    settings.PAYMENT_GATEWAYS = ["cmi", "sandbox"]
    settings.CMI_CLIENT_ID = "600000000"
    settings.CMI_STORE_KEY = "store-key"
    client = Api(customer)
    ref = ok(client.post("/bookings", booking_payload(provider)), 201)["reference"]
    ok(Api(provider.user).post(f"/pro/bookings/{ref}/accept", {}))
    checkout = ok(client.post(f"/bookings/{ref}/pay", {"gateway": "cmi"}))
    page = client.client.get(checkout["checkout_url"].split("localhost:8000", 1)[1])
    assert page.status_code == 200 and b'name="HASH"' in page.content and b'value="420.00"' in page.content

    fields = {
        "oid": checkout["payment_reference"],
        "ProcReturnCode": "00",
        "Response": "Approved",
        "TransId": "42",
    }
    raw = Client()
    bad = raw.post("/pay/callback/cmi/", {**fields, "HASH": "forged"})
    assert bad.status_code == 400
    assert Booking.objects.get(reference=ref).status == "awaiting_payment"
    good = raw.post("/pay/callback/cmi/", {**fields, "HASH": compute_hash(fields, "store-key")})
    assert good.status_code == 200 and good.content == b"ACTION=POSTAUTH"
    assert Booking.objects.get(reference=ref).status == "confirmed"
    # Duplicate notifications are harmless.
    assert (
        raw.post("/pay/callback/cmi/", {**fields, "HASH": compute_hash(fields, "store-key")}).status_code
        == 200
    )
    assert Earning.objects.filter(booking__reference=ref).count() == 1


def test_health_and_openapi() -> None:
    assert Client().get("/health/").json() == {"status": "ok", "database": "ok"}
    schema = Client().get("/api/v1/openapi.json").json()
    assert schema["info"]["title"] == "Maalem API"
    assert "/api/v1/bookings/{reference}/pay" in schema["paths"]
