"""Demo data for local development and staging. Refuses to run in production.

Creates an administrator, a staff account, two customers and approved professionals
with services and weekly hours, spread over several Moroccan cities. Unless
``--no-activity`` is given, it also creates bookings in several states (a request
waiting for an answer, one waiting for payment, a confirmed job and a finished, paid
and reviewed one), with messages, and a month of business for the back office, so every
screen of the apps has something to show. Every demo account uses the password
given with ``--password`` (default: ``maalem-demo``). Running it again changes nothing.
"""

from datetime import datetime, time, timedelta
from typing import Any

from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction
from django.utils import timezone

from maalem.accounts.models import User
from maalem.bookings import services as bookings
from maalem.bookings.models import Booking, BookingKind
from maalem.catalog.models import ServiceCategory
from maalem.geo.models import City
from maalem.messaging.services import get_or_create_conversation, send_message
from maalem.payments import services as payments
from maalem.providers.availability import available_slots
from maalem.providers.models import AvailabilityRule, ProviderProfile, ProviderService, ProviderStatus
from maalem.providers.services import unique_slug
from maalem.reviews.services import create_review, reply_to_review

from ._demo_month import seed_month

PROS: list[dict[str, Any]] = [
    {
        "email": "youssef.plombier@demo.maalem.ma",
        "name": "Youssef El Amrani",
        "display": "Youssef Plomberie",
        "headline": "Plombier depuis 12 ans, intervention rapide à Tanger",
        "city": "tanger",
        "categories": ["plomberie"],
        "districts": ["centre-ville", "iberia", "california", "malabata"],
        "years": 12,
        "consultation": 5000,
        "services": [
            ("plomberie", "Réparation de fuite", "fixed", 25000, 60),
            ("plomberie", "Installation chauffe-eau", "fixed", 45000, 120),
            ("plomberie", "Débouchage canalisation", "fixed", 30000, 60),
            ("plomberie", "Rénovation salle de bain", "on_quote", None, 240),
        ],
    },
    {
        "email": "karim.elec@demo.maalem.ma",
        "name": "Karim Benali",
        "display": "Karim Électricité",
        "headline": "Électricien certifié · dépannage et installation",
        "city": "tanger",
        "categories": ["electricite", "climatisation"],
        "districts": [],
        "years": 8,
        "consultation": 0,
        "services": [
            ("electricite", "Dépannage électrique", "hourly", 15000, 60),
            ("electricite", "Installation de prises et interrupteurs", "fixed", 8000, 30),
            ("climatisation", "Entretien climatiseur", "fixed", 30000, 90),
            ("climatisation", "Installation climatiseur split", "fixed", 90000, 180),
        ],
    },
    {
        "email": "salma.clean@demo.maalem.ma",
        "name": "Salma Ouazzani",
        "display": "Salma Nettoyage",
        "headline": "Ménage soigné pour appartements, riads et bureaux",
        "city": "marrakech",
        "categories": ["nettoyage"],
        "districts": ["medina", "gueliz", "hivernage"],
        "years": 5,
        "consultation": 0,
        "services": [
            ("nettoyage", "Ménage appartement", "hourly", 6000, 120),
            ("nettoyage", "Nettoyage fin de chantier", "per_sqm", 1500, 240),
        ],
    },
    {
        "email": "hamid.peinture@demo.maalem.ma",
        "name": "Hamid Tazi",
        "display": "Atelier Hamid Peinture",
        "headline": "Peinture, enduits et décoration",
        "city": "tanger",
        "categories": ["peinture", "bricolage"],
        "districts": ["beni-makada", "charf", "souani", "dradeb", "mesnana"],
        "years": 15,
        "consultation": 10000,
        "services": [
            ("peinture", "Peinture d'une pièce", "fixed", 120000, 480),
            ("peinture", "Peinture au m²", "per_sqm", 3500, 240),
            ("bricolage", "Montage de meubles", "hourly", 10000, 60),
        ],
    },
    {
        "email": "rachid.froid@demo.maalem.ma",
        "name": "Rachid Bennani",
        "display": "Rachid Froid & Clim",
        "headline": "Climatisation et électroménager à Casablanca",
        "city": "casablanca",
        "categories": ["climatisation", "electromenager"],
        "districts": ["maarif", "gauthier", "racine", "bourgogne", "centre-ville"],
        "years": 10,
        "consultation": 8000,
        "services": [
            ("climatisation", "Entretien climatiseur", "fixed", 35000, 90),
            ("climatisation", "Recharge de gaz", "fixed", 50000, 60),
            ("electromenager", "Réparation lave-linge", "fixed", 30000, 90),
        ],
    },
    {
        "email": "nadia.jardins@demo.maalem.ma",
        "name": "Nadia Alaoui",
        "display": "Nadia Jardins",
        "headline": "Entretien de jardins et terrasses à Rabat",
        "city": "rabat",
        "categories": ["jardinage"],
        "districts": ["souissi", "hay-riad", "agdal"],
        "years": 7,
        "consultation": 0,
        "services": [
            ("jardinage", "Tonte et entretien", "hourly", 8000, 120),
            ("jardinage", "Taille de haies", "fixed", 40000, 180),
        ],
    },
    {
        "email": "driss.zellige@demo.maalem.ma",
        "name": "Driss Fassi",
        "display": "Driss Zellige",
        "headline": "Zellige et carrelage traditionnels de Fès",
        "city": "fes",
        "categories": ["maconnerie"],
        "districts": [],
        "years": 20,
        "consultation": 10000,
        "services": [
            ("maconnerie", "Pose de zellige", "per_sqm", 45000, 240),
            ("maconnerie", "Rénovation de fontaine", "on_quote", None, 480),
        ],
    },
    {
        "email": "ayoub.menuiserie@demo.maalem.ma",
        "name": "Ayoub Amazigh",
        "display": "Ayoub Menuiserie",
        "headline": "Portes, placards et meubles sur mesure à Agadir",
        "city": "agadir",
        "categories": ["menuiserie"],
        "districts": ["talborjt", "founty", "dakhla"],
        "years": 9,
        "consultation": 5000,
        "services": [
            ("menuiserie", "Réglage de portes", "fixed", 15000, 60),
            ("menuiserie", "Placard sur mesure", "on_quote", None, 480),
        ],
    },
]


class Command(BaseCommand):
    """Create demo accounts, professionals and bookings (development and staging only)."""

    help = "Create demo accounts and professionals (development and staging only)."

    def add_arguments(self, parser):
        parser.add_argument("--password", default="maalem-demo")
        parser.add_argument(
            "--no-activity",
            dest="activity",
            action="store_false",
            help="Only create accounts and professionals, without bookings or messages.",
        )

    @transaction.atomic
    def handle(self, *args, password: str, activity: bool = True, **options):
        if settings.MAALEM_ENV == "production":
            raise CommandError("Demo data must never be loaded in production.")
        cities = {city.slug: city for city in City.objects.all()}
        city = cities["tanger"]  # Where the demo customers live.

        def account(email: str, name: str, **extra: object) -> User:
            user, created = User.objects.get_or_create(
                email=email, defaults={"full_name": name, "city": city, **extra}
            )
            if created:
                user.set_password(password)
                user.save()
            return user

        account("admin@demo.maalem.ma", "Direction Maalem", is_staff=True, is_superuser=True)
        account("staff@demo.maalem.ma", "Équipe Maalem", is_staff=True)
        account("amina@demo.maalem.ma", "Amina Customer", phone="+212612345678")
        account("omar@demo.maalem.ma", "Omar Client", phone="+212698765432", preferred_language="ar")

        for spec in PROS:
            pro_city = cities[spec["city"]]
            user = account(spec["email"], spec["name"], phone="+212600000000", city=pro_city)
            if hasattr(user, "provider_profile"):
                continue
            profile = ProviderProfile.objects.create(
                user=user,
                slug=unique_slug(spec["display"]),
                display_name=spec["display"],
                headline=spec["headline"],
                bio=spec["headline"] + ". Devis gratuit sur place ou après consultation.",
                city=pro_city,
                years_experience=spec["years"],
                languages=["ar", "fr"],
                consultation_price=spec["consultation"],
                status=ProviderStatus.APPROVED,
                is_verified=True,
            )
            profile.categories.set(ServiceCategory.objects.filter(slug__in=spec["categories"]))
            profile.districts.set(pro_city.districts.filter(slug__in=spec["districts"]))
            for order, (category, title, unit, price, duration) in enumerate(spec["services"]):
                ProviderService.objects.create(
                    provider=profile,
                    category=ServiceCategory.objects.get(slug=category),
                    title=title,
                    pricing_unit=unit,
                    price_amount=price,
                    estimated_duration_minutes=duration,
                    sort_order=order,
                )
            for weekday in range(6):  # Monday to Saturday
                AvailabilityRule.objects.create(
                    provider=profile, weekday=weekday, start_time=time(9), end_time=time(13)
                )
                if weekday != 4:  # Friday afternoon off
                    AvailabilityRule.objects.create(
                        provider=profile, weekday=weekday, start_time=time(15), end_time=time(19)
                    )
        if activity and seed_activity():
            others = [
                account("leila@demo.maalem.ma", "Leïla Berrada", city=cities["casablanca"]),
                account("mehdi@demo.maalem.ma", "Mehdi Chraïbi", city=cities["rabat"]),
                account("sofia@demo.maalem.ma", "Sofia Naciri", city=cities["marrakech"]),
            ]
            applicant = account("samira.serrures@demo.maalem.ma", "Samira Idrissi", city=cities["casablanca"])
            seed_month(others, applicant)
        self.stdout.write(self.style.SUCCESS(f"Demo data ready. Password for every demo account: {password}"))


def _first_slot(provider: ProviderProfile, duration_minutes: int, skip: int = 0) -> datetime:
    """A free start time in the coming weeks, so the booking passes the usual checks."""
    days = available_slots(provider, timezone.localdate(), 21, duration_minutes)
    slots = [slot for _, day_slots in days for slot in day_slots]
    if len(slots) <= skip:
        raise CommandError(f"{provider.display_name} has no free slot for the demo bookings.")
    return slots[skip]


def _book(customer: User, slug: str, *, skip: int = 0, description: str) -> Booking:
    provider = ProviderProfile.objects.get(slug=slug)
    # A priced service short enough to fit in a half day of opening hours.
    service = (
        provider.services.exclude(pricing_unit="on_quote")
        .filter(estimated_duration_minutes__lte=180)
        .order_by("sort_order")
        .first()
    )
    assert service is not None
    duration = 60 if service.pricing_unit == "hourly" else service.estimated_duration_minutes
    served = provider.districts.first() or provider.city.districts.first()
    assert served is not None
    return bookings.create_booking(
        customer,
        bookings.BookingRequest(
            provider=provider,
            kind=BookingKind.SERVICE,
            scheduled_start=_first_slot(provider, duration, skip),
            district=served,
            address_line="12 rue de la Liberté, 2e étage",
            description=description,
            service=service,
        ),
    )


def _pay(booking: Booking) -> Booking:
    payment = payments.start_payment(booking, booking.customer, "sandbox")
    payments.mark_payment_succeeded(payment.reference, f"demo-{payment.reference}", {"demo": True})
    booking.refresh_from_db()
    return booking


def seed_activity() -> bool:
    """Bookings in several states between the demo customers and professionals. False when they were
    already there.
    """
    amina = User.objects.get(email="amina@demo.maalem.ma")
    omar = User.objects.get(email="omar@demo.maalem.ma")
    if Booking.objects.filter(customer__in=[amina, omar]).exists():
        return False
    youssef = User.objects.get(email="youssef.plombier@demo.maalem.ma")
    karim = User.objects.get(email="karim.elec@demo.maalem.ma")
    hamid = User.objects.get(email="hamid.peinture@demo.maalem.ma")

    # A job that is finished, paid, confirmed and reviewed: it moves to the past first.
    done = _book(amina, "youssef-plomberie", description="Le chauffe-eau fuit sous l'évier de la cuisine.")
    bookings.accept_booking(done, youssef, note="Je passe avec les joints de rechange.")
    _pay(done)
    shift = done.scheduled_start - (timezone.now() - timedelta(days=4))
    Booking.objects.filter(pk=done.pk).update(
        scheduled_start=done.scheduled_start - shift, scheduled_end=done.scheduled_end - shift
    )
    done.refresh_from_db()
    done = bookings.start_booking(done, youssef)
    done = bookings.complete_booking(done, youssef, note="Joints changés, plus de fuite.")
    done = bookings.confirm_completion(done, amina)
    review = create_review(done, amina, 5, "Ponctuel, propre et très professionnel. Je recommande.")
    reply_to_review(review, youssef, "Merci Amina, au plaisir de vous aider à nouveau.")

    # A confirmed job coming up, a request waiting for payment, and one waiting for an answer.
    upcoming = _book(amina, "atelier-hamid-peinture", description="Monter une armoire et deux étagères.")
    bookings.accept_booking(upcoming, hamid)
    _pay(upcoming)
    to_pay = _book(amina, "karim-electricite", description="Deux prises ne marchent plus dans la chambre.")
    bookings.accept_booking(to_pay, karim, note="Prévoir l'accès au tableau électrique.")
    _book(omar, "youssef-plomberie", skip=1, description="Changer le robinet de la salle de bain.")

    conversation = get_or_create_conversation(amina, done.provider)
    send_message(conversation, amina, "Bonjour Youssef, pouvez-vous aussi regarder la chasse d'eau ?")
    send_message(conversation, youssef, "Bien sûr, je prendrai le kit de réparation. Dites-moi quand.")
    return True
