"""A month of demo business for the back office: finished jobs between other demo customers and the
professionals, some reviews, a professional to review, a dispute and a payout request.
"""

from datetime import datetime, time, timedelta
from random import Random

from django.utils import timezone

from maalem.accounts.models import User
from maalem.bookings.models import Booking, BookingEvent, BookingKind, BookingStatus
from maalem.catalog.models import ServiceCategory
from maalem.disputes.services import open_dispute
from maalem.payments.fees import fees_for
from maalem.payments.models import Earning, EarningStatus, Payment, PaymentStatus
from maalem.payments.services import request_payout
from maalem.providers.models import ProviderProfile, ProviderService
from maalem.providers.services import unique_slug
from maalem.reviews.models import Review
from maalem.reviews.services import refresh_provider_rating

COMMENTS = [
    (5, "Travail soigné et à l'heure. Merci !"),
    (4, "Bon travail, un peu de retard."),
    (5, "Très professionnel, je le recommande."),
    (4, "Prix correct et chantier laissé propre."),
    (5, "Rapide, clair et sympathique."),
    (3, "Correct, mais il a fallu revenir une deuxième fois."),
]
ADDRESS = "8 avenue Hassan II"


def _finished_job(customer: User, service: ProviderService, asked_at: datetime) -> Booking:
    """A job that went through every step in the past, written down as the services would have."""
    provider = service.provider
    start = asked_at + timedelta(days=1)
    quantity = 2 if service.pricing_unit == "hourly" else 20 if service.pricing_unit == "per_sqm" else 1
    fees = fees_for(
        (service.price_amount or 0) * quantity,
        city_id=provider.city_id,
        category_id=service.category_id,
        booking_kind=BookingKind.SERVICE,
    )
    district = provider.districts.first() or provider.city.districts.first()
    assert district is not None
    booking = Booking.objects.create(
        kind=BookingKind.SERVICE,
        status=BookingStatus.COMPLETED,
        customer=customer,
        provider=provider,
        service=service,
        category=service.category,
        title=service.title,
        pricing_unit=service.pricing_unit,
        quantity=quantity,
        base_amount=fees.base_amount,
        scheduled_start=start,
        scheduled_end=start + timedelta(minutes=service.estimated_duration_minutes),
        district=district,
        address_line=ADDRESS,
        description="Travaux de démonstration.",
        accepted_at=asked_at,
        confirmed_at=asked_at,
        started_at=start,
        completed_at=start,
        release_at=start,
    )
    Booking.objects.filter(pk=booking.pk).update(created_at=asked_at)
    BookingEvent.objects.create(booking=booking, actor=provider.user, to_status=BookingStatus.COMPLETED)
    payment = Payment.objects.create(
        booking=booking,
        customer=customer,
        gateway="sandbox",
        status=PaymentStatus.SUCCEEDED,
        base_amount=fees.base_amount,
        customer_fee=fees.customer_fee,
        total_amount=fees.total_amount,
        provider_commission=fees.provider_commission,
        provider_net=fees.provider_net,
        fee_policy=fees.policy,
        fee_policy_snapshot=fees.policy.snapshot() if fees.policy else {},
        paid_at=asked_at + timedelta(minutes=30),
    )
    Earning.objects.create(
        booking=booking,
        provider=provider,
        payment=payment,
        amount=fees.provider_net,
        status=EarningStatus.PAID_OUT,
        available_at=start,
    )
    return booking


def seed_month(customers: list[User], applicant: User) -> None:
    """Add the month. ``customers`` have no other bookings, and ``applicant`` has no profile yet."""
    random = Random(7)
    today = timezone.localdate()
    services = list(
        ProviderService.objects.exclude(pricing_unit="on_quote")
        .select_related("provider__user", "provider__city", "category")
        .order_by("pk")
    )
    for days_ago in range(30, 1, -1):
        for _ in range(random.choice([0, 1, 1, 2, 2, 3])):
            hour = time(random.randint(9, 17), random.choice([0, 15, 30, 45]))
            asked_at = timezone.make_aware(datetime.combine(today - timedelta(days=days_ago), hour))
            booking = _finished_job(random.choice(customers), random.choice(services), asked_at)
            if random.random() < 0.4:
                rating, comment = random.choice(COMMENTS)
                review = Review.objects.create(
                    booking=booking,
                    customer=booking.customer,
                    provider=booking.provider,
                    rating=rating,
                    comment=comment,
                )
                Review.objects.filter(pk=review.pk).update(created_at=asked_at + timedelta(days=1, hours=3))
    for number, person in enumerate([*customers, applicant]):
        User.objects.filter(pk=person.pk).update(date_joined=timezone.now() - timedelta(days=3 + 8 * number))
    for provider in ProviderProfile.objects.all():
        done = provider.bookings.filter(status=BookingStatus.COMPLETED).count()
        ProviderProfile.objects.filter(pk=provider.pk).update(completed_jobs=done)
        refresh_provider_rating(provider.pk)

    _applicant_profile(applicant)
    _payout_request()
    _dispute()


def _applicant_profile(user: User) -> None:
    assert user.city is not None
    profile = ProviderProfile.objects.create(
        user=user,
        slug=unique_slug("Samira Serrurerie"),
        display_name="Samira Serrurerie",
        headline="Ouverture de portes et serrures à Casablanca",
        bio="Serrurière depuis six ans, je me déplace le soir et le week-end.",
        city=user.city,
        years_experience=6,
        languages=["ar", "fr"],
    )
    category = ServiceCategory.objects.get(slug="serrurerie")
    profile.categories.set([category])
    ProviderService.objects.create(
        provider=profile,
        category=category,
        title="Ouverture de porte",
        pricing_unit="fixed",
        price_amount=20000,
        estimated_duration_minutes=45,
    )


def _payout_request() -> None:
    nadia = ProviderProfile.objects.get(user__email="nadia.jardins@demo.maalem.ma")
    nadia.payout_account_holder, nadia.payout_rib = nadia.user.full_name, "0" * 24
    nadia.save(update_fields=["payout_account_holder", "payout_rib", "updated_at"])
    nadia.earnings.update(status=EarningStatus.AVAILABLE)
    request_payout(nadia)


def _dispute() -> None:
    rachid = ProviderProfile.objects.get(user__email="rachid.froid@demo.maalem.ma")
    booking = rachid.bookings.filter(status=BookingStatus.COMPLETED).order_by("-created_at").first()
    assert booking is not None
    # As if it had just been finished: the customer can still complain.
    Booking.objects.filter(pk=booking.pk).update(release_at=timezone.now() + timedelta(days=1))
    booking.earning.status = EarningStatus.HELD
    booking.earning.save(update_fields=["status"])
    open_dispute(
        booking,
        booking.customer,
        "incomplete",
        "La climatisation refroidit moins bien qu'avant son passage, et il ne répond plus.",
    )
