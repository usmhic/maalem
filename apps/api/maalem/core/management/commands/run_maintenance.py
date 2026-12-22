"""Periodic jobs: expire unanswered/unpaid requests and release held earnings.

Run it every few minutes, either from a scheduler (cron, systemd timer,
Kubernetes CronJob) or as a long-running process with ``--every``::

    python manage.py run_maintenance             # once
    python manage.py run_maintenance --every 300 # loop, every 5 minutes
"""

import logging
import time

from django.core.management.base import BaseCommand

from maalem.bookings.services import expire_stale_bookings
from maalem.payments.services import release_due_earnings

logger = logging.getLogger(__name__)


class Command(BaseCommand):
    """Expire stale bookings and release earnings whose dispute window is over, once or every N
    seconds.
    """

    help = "Expire stale bookings and release earnings whose dispute window is over."

    def add_arguments(self, parser):
        parser.add_argument("--every", type=int, default=0, help="Repeat every N seconds.")

    def handle(self, *args, every: int = 0, **options):
        while True:
            try:
                expired = expire_stale_bookings()
                released = release_due_earnings()
                self.stdout.write(f"expired={expired} released={released}")
            except Exception:
                if not every:
                    raise
                logger.exception("Maintenance run failed")
            if not every:
                return
            time.sleep(every)
