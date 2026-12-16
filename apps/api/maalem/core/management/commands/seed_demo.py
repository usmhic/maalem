"""Demo data for local development and staging. Refuses to run in production.

Creates a staff account, two customers and approved professionals with services,
weekly hours and a few reviews. Every demo account uses the password given with
``--password`` (default: ``maalem-demo``).
"""

from datetime import time
from typing import Any

from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction

from maalem.accounts.models import User
from maalem.catalog.models import ServiceCategory
from maalem.geo.models import City
from maalem.providers.models import AvailabilityRule, ProviderProfile, ProviderService, ProviderStatus
from maalem.providers.services import unique_slug

PROS: list[dict[str, Any]] = [
    {
        "email": "youssef.plombier@demo.maalem.ma",
        "name": "Youssef El Amrani",
        "display": "Youssef Plomberie",
        "headline": "Plombier depuis 12 ans, intervention rapide à Tanger",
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
        "headline": "Ménage soigné pour appartements et bureaux",
        "categories": ["nettoyage"],
        "districts": ["marshan", "kasbah", "medina", "centre-ville"],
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
]


class Command(BaseCommand):
    help = "Create demo accounts and professionals (development and staging only)."

    def add_arguments(self, parser):
        parser.add_argument("--password", default="maalem-demo")

    @transaction.atomic
    def handle(self, *args, password: str, **options):
        if settings.MAALEM_ENV == "production":
            raise CommandError("Demo data must never be loaded in production.")
        city = City.objects.get(slug="tanger")

        def account(email: str, name: str, **extra: object) -> User:
            user, created = User.objects.get_or_create(
                email=email, defaults={"full_name": name, "city": city, **extra}
            )
            if created:
                user.set_password(password)
                user.save()
            return user

        account("staff@demo.maalem.ma", "Équipe Maalem", is_staff=True)
        account("amina@demo.maalem.ma", "Amina Customer", phone="+212612345678")
        account("omar@demo.maalem.ma", "Omar Client", phone="+212698765432", preferred_language="ar")

        for spec in PROS:
            user = account(spec["email"], spec["name"], phone="+212600000000")
            if hasattr(user, "provider_profile"):
                continue
            profile = ProviderProfile.objects.create(
                user=user,
                slug=unique_slug(spec["display"]),
                display_name=spec["display"],
                headline=spec["headline"],
                bio=spec["headline"] + ". Devis gratuit sur place ou après consultation.",
                city=city,
                years_experience=spec["years"],
                languages=["ar", "fr"],
                consultation_price=spec["consultation"],
                status=ProviderStatus.APPROVED,
                is_verified=True,
            )
            profile.categories.set(ServiceCategory.objects.filter(slug__in=spec["categories"]))
            profile.districts.set(city.districts.filter(slug__in=spec["districts"]))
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
        self.stdout.write(self.style.SUCCESS(f"Demo data ready. Password for every demo account: {password}"))
