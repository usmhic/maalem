#!/usr/bin/env python3
"""Record API responses used by the app's tests and screenshots.

Run against a local API loaded with `manage.py seed_demo`:

    python3 tool/capture_fixtures.py http://localhost:8000

Each response is saved as test/fixtures/<name>.json. Reference data that the API
translates (services, neighbourhoods and the pros who offer them) is also saved in
Arabic, English and Spanish as <name>.<lang>.json. Only the standard library is used.
"""

import json
import sys
import urllib.request
from pathlib import Path

PASSWORD = "maalem-demo"
OUT = Path(__file__).resolve().parent.parent / "test" / "fixtures"


def call(
    base: str, path: str, token: str | None = None, body: object | None = None, lang: str = "fr"
) -> object:
    data = json.dumps(body).encode() if body is not None else None
    request = urllib.request.Request(f"{base}/api/v1{path}", data=data, method="POST" if data else "GET")
    request.add_header("Accept-Language", lang)
    request.add_header("Content-Type", "application/json")
    if token:
        request.add_header("Authorization", f"Bearer {token}")
    with urllib.request.urlopen(request) as response:
        return json.load(response)


def login(base: str, email: str) -> str:
    tokens = call(base, "/auth/login", body={"email": email, "password": PASSWORD})
    return tokens["access_token"]  # type: ignore[index]


def save(name: str, value: object) -> None:
    (OUT / f"{name}.json").write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def main(base: str) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    save("config", call(base, "/config"))
    save("categories", call(base, "/categories"))
    save("cities", call(base, "/cities"))
    save("districts", call(base, "/cities/tanger/districts"))
    save("providers", call(base, "/providers"))
    slug = "youssef-plomberie"
    save("provider", call(base, f"/providers/{slug}"))
    save("provider_reviews", call(base, f"/providers/{slug}/reviews"))
    for lang in ("ar", "en", "es"):
        save(f"categories.{lang}", call(base, "/categories", lang=lang))
        save(f"cities.{lang}", call(base, "/cities", lang=lang))
        save(f"districts.{lang}", call(base, "/cities/tanger/districts", lang=lang))
        save(f"providers.{lang}", call(base, "/providers", lang=lang))
        save(f"provider.{lang}", call(base, f"/providers/{slug}", lang=lang))

    customer = login(base, "amina@demo.maalem.ma")
    save("me_customer", call(base, "/me", customer))
    active = call(base, "/bookings?scope=active", customer)
    save("bookings_active", active)
    save("bookings_past", call(base, "/bookings?scope=past", customer))
    by_status = {b["status"]: b["reference"] for b in active["items"]}  # type: ignore[index]
    past = call(base, "/bookings?scope=past", customer)
    by_status.update({b["status"]: b["reference"] for b in past["items"]})  # type: ignore[index]
    for status in ("awaiting_payment", "confirmed", "completed"):
        if status in by_status:
            save(f"booking_{status}", call(base, f"/bookings/{by_status[status]}", customer))
    conversations = call(base, "/conversations", customer)
    save("conversations", conversations)
    if conversations:
        first = conversations[0]["id"]  # type: ignore[index]
        save("messages", call(base, f"/conversations/{first}/messages", customer))
    save("notifications", call(base, "/notifications", customer))

    pro = login(base, "youssef.plombier@demo.maalem.ma")
    save("me_provider", call(base, "/me", pro))
    save("pro_conversations", call(base, "/conversations", pro))
    save("pro_dashboard", call(base, "/pro/dashboard", pro))
    save("pro_profile", call(base, "/pro/profile", pro))
    pro_bookings = call(base, "/pro/bookings?scope=active", pro)
    save("pro_bookings", pro_bookings)
    pending = [b for b in pro_bookings["items"] if b["status"] == "pending"]  # type: ignore[index]
    if pending:
        save("pro_booking_pending", call(base, f"/pro/bookings/{pending[0]['reference']}", pro))
    save("pro_services", call(base, "/pro/services", pro))
    save("pro_availability", call(base, "/pro/availability", pro))
    save("pro_time_off", call(base, "/pro/time-off", pro))
    save("pro_earnings_summary", call(base, "/pro/earnings/summary", pro))
    save("pro_earnings", call(base, "/pro/earnings", pro))
    save("pro_payouts", call(base, "/pro/payouts", pro))
    save("pro_reviews", call(base, "/pro/reviews", pro))
    print(f"Saved fixtures to {OUT}")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000")
