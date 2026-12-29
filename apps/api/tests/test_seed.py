import pytest
from conftest import Api, ok
from django.core.management import CommandError, call_command

from maalem.accounts.models import User
from maalem.bookings.models import Booking, BookingStatus
from maalem.messaging.models import Message
from maalem.providers.models import ProviderProfile
from maalem.reviews.models import Review


@pytest.mark.django_db
def test_seed_demo_creates_accounts_and_activity_once() -> None:
    call_command("seed_demo", verbosity=0)
    call_command("seed_demo", verbosity=0)  # running it again changes nothing

    assert ProviderProfile.objects.filter(status="approved").count() == 8
    main = Booking.objects.filter(customer__email__in=["amina@demo.maalem.ma", "omar@demo.maalem.ma"])
    statuses = sorted(main.values_list("status", flat=True))
    assert statuses == sorted(
        [
            BookingStatus.COMPLETED,
            BookingStatus.CONFIRMED,
            BookingStatus.AWAITING_PAYMENT,
            BookingStatus.PENDING,
        ]
    )
    review = Review.objects.get(booking__in=main)
    assert review.rating == 5 and review.provider_reply
    assert Message.objects.count() == 2

    # The back office has a month to show, and something of each kind to do.
    assert Booking.objects.exclude(pk__in=main).count() > 30
    admin = User.objects.get(email="admin@demo.maalem.ma")
    stats = ok(Api(admin).get("/staff/stats"))
    waiting = ("providers_pending", "open_disputes", "payouts_requested")
    assert [stats[key] for key in waiting] == [1, 1, 1]
    assert stats["platform_revenue_last_30_days"] > 0


@pytest.mark.django_db
def test_seed_demo_without_activity() -> None:
    call_command("seed_demo", "--no-activity", verbosity=0)
    assert ProviderProfile.objects.count() == 8
    assert not Booking.objects.exists()


@pytest.mark.django_db
def test_seed_demo_refuses_production(settings) -> None:
    settings.MAALEM_ENV = "production"
    with pytest.raises(CommandError):
        call_command("seed_demo", verbosity=0)


@pytest.mark.django_db
def test_seed_demo_spreads_pros_over_cities() -> None:
    call_command("seed_demo", "--no-activity", verbosity=0)
    cities = set(ProviderProfile.objects.values_list("city__slug", flat=True))
    assert {"casablanca", "rabat", "marrakech", "tanger", "fes", "agadir"} <= cities
