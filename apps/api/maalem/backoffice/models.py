"""The log of what staff did."""

from django.conf import settings
from django.db import models


class StaffAction(models.Model):
    """One thing a staff member did in the back office. Never changed afterwards."""

    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    actor = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+"
    )
    action = models.CharField(max_length=40, help_text="What was done, such as provider.approve.")
    target = models.CharField(max_length=160, help_text="To whom or to what, as people name it.")
    note = models.CharField(max_length=255, blank=True)

    class Meta:
        ordering = ["-created_at", "-id"]

    def __str__(self) -> str:
        return f"{self.action} {self.target}"
