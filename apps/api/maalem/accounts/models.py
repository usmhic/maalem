"""Users, identified by email address, and their refresh tokens."""

from django.contrib.auth.models import AbstractUser, BaseUserManager
from django.db import models

from maalem.core.models import TimeStampedModel

# A deleted account keeps its bookings under an address at this domain.
DELETED_EMAIL_DOMAIN = "deleted.maalem.invalid"


class Language(models.TextChoices):
    """Language of a user's emails and notifications."""

    FRENCH = "fr", "Français"
    ARABIC = "ar", "العربية"
    ENGLISH = "en", "English"
    SPANISH = "es", "Español"


class UserManager(BaseUserManager["User"]):
    """Creates users identified by email address."""

    use_in_migrations = True

    def _create_user(self, email: str, password: str | None, **extra: object) -> User:
        if not email:
            raise ValueError("An email address is required.")
        user = self.model(email=self.normalize_email(email).lower(), **extra)
        user.set_password(password)
        user.save(using=self._db)
        return user

    def create_user(self, email: str, password: str | None = None, **extra: object) -> User:
        extra.setdefault("is_staff", False)
        extra.setdefault("is_superuser", False)
        return self._create_user(email, password, **extra)

    def create_superuser(self, email: str, password: str | None = None, **extra: object) -> User:
        extra.setdefault("is_staff", True)
        extra.setdefault("is_superuser", True)
        return self._create_user(email, password, **extra)


class User(AbstractUser):
    """A Maalem account. Every account can book services; an account with a
    provider profile can also sell services; staff accounts run the back office, and
    administrators (superusers) also choose the staff and set cities, categories and fees."""

    username = None  # type: ignore[assignment]
    first_name = None  # type: ignore[assignment]
    last_name = None  # type: ignore[assignment]

    email = models.EmailField(unique=True)
    full_name = models.CharField(max_length=150)
    phone = models.CharField(max_length=16, blank=True, help_text="E.164, e.g. +212612345678")
    preferred_language = models.CharField(max_length=2, choices=Language.choices, default=Language.FRENCH)
    city = models.ForeignKey("geo.City", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    # Incremented to invalidate every access token of the user (logout everywhere,
    # password change, account suspension).
    token_version = models.PositiveIntegerField(default=0)

    objects = UserManager()  # type: ignore[misc]

    USERNAME_FIELD = "email"
    REQUIRED_FIELDS = ["full_name"]

    def __str__(self) -> str:
        return self.email

    @property
    def provider_or_none(self):
        return getattr(self, "provider_profile", None)

    @property
    def roles(self) -> list[str]:
        roles = ["customer"]
        if self.provider_or_none is not None:
            roles.append("provider")
        if self.is_staff:
            roles.append("staff")
        if self.is_superuser:
            roles.append("admin")
        return roles


class RefreshToken(TimeStampedModel):
    """Long-lived, rotating refresh token. Only a SHA-256 hash is stored.

    Tokens issued from the same login share a ``family``; presenting an already
    rotated token revokes the whole family (refresh token reuse detection).
    """

    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="refresh_tokens")
    token_hash = models.CharField(max_length=64, unique=True)
    family = models.CharField(max_length=32, db_index=True)
    expires_at = models.DateTimeField()
    revoked_at = models.DateTimeField(null=True, blank=True)
    user_agent = models.CharField(max_length=255, blank=True)

    def __str__(self) -> str:
        return f"{self.user_id}:{self.family}"
