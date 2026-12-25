"""Resetting a forgotten password with a link sent by email.

A reset token is ``<user id>.<signature>``. Nothing is stored: the signature covers the current
password hash, the last login and the token version, so a link stops working once it is used,
once the user logs in or signs out everywhere, and after ``PASSWORD_RESET_TIMEOUT``.
"""

from __future__ import annotations

import hashlib

from django.conf import settings
from django.contrib.auth.tokens import PasswordResetTokenGenerator
from django.core.cache import cache
from django.core.mail import send_mail
from django.tasks import task
from django.utils.encoding import force_bytes, force_str
from django.utils.http import urlsafe_base64_decode, urlsafe_base64_encode

from maalem.core.i18n import normalize_language

from .models import User

# Emails one address can receive in an hour, whoever asks for them.
EMAILS_PER_HOUR = 5

# (subject, body) in each language. {link} is the page that sets the new password.
TEXTS = {
    "fr": (
        "Réinitialiser votre mot de passe",
        "Bonjour {name},\n\n"
        "Choisissez un nouveau mot de passe avec ce lien. Il est valable une heure et ne sert "
        "qu'une fois :\n\n{link}\n\n"
        "Si vous n'avez rien demandé, ignorez cet e-mail : votre mot de passe ne change pas.",
    ),
    "ar": (
        "إعادة تعيين كلمة المرور",
        "مرحبًا {name}،\n\n"
        "اختر كلمة مرور جديدة من خلال هذا الرابط. يبقى صالحًا لمدة ساعة ويُستعمل مرة واحدة فقط:"
        "\n\n{link}\n\n"
        "إذا لم تطلب ذلك فتجاهل هذه الرسالة، ولن تتغيّر كلمة مرورك.",
    ),
    "en": (
        "Reset your password",
        "Hello {name},\n\n"
        "Choose a new password with this link. It is valid for one hour and works once:"
        "\n\n{link}\n\n"
        "If you did not ask for this, ignore this email: your password stays the same.",
    ),
    "es": (
        "Restablecer tu contraseña",
        "Hola, {name}:\n\n"
        "Elige una nueva contraseña con este enlace. Es válido durante una hora y solo sirve una "
        "vez:\n\n{link}\n\n"
        "Si no lo has pedido, ignora este correo: tu contraseña no cambia.",
    ),
}


class _TokenGenerator(PasswordResetTokenGenerator):
    def _make_hash_value(self, user: User, timestamp: int) -> str:  # type: ignore[override]
        return f"{super()._make_hash_value(user, timestamp)}{user.token_version}"


_generator = _TokenGenerator()


def make_token(user: User) -> str:
    """A token that lets its bearer set a new password for ``user``, once."""
    return f"{urlsafe_base64_encode(force_bytes(user.pk))}.{_generator.make_token(user)}"


def user_for_token(token: str) -> User | None:
    """The active user a token was made for, or None when it is invalid, used or expired.

    Locks the user, so call it in a transaction: two requests cannot use the same token.
    """
    encoded, _, signature = token.partition(".")
    try:
        pk = int(force_str(urlsafe_base64_decode(encoded)))
    except ValueError, OverflowError:
        return None
    if not 0 < pk < 2**63:
        return None
    user = User.objects.select_for_update().filter(pk=pk, is_active=True).first()
    return user if user is not None and _generator.check_token(user, signature) else None


def request_reset(email: str) -> None:
    """Email a reset link to the account with this address, if there is one.

    The account is looked up in the background task, so neither the answer nor the time it takes
    tells a caller whether the address has an account.
    """
    key = f"password-reset:{hashlib.sha256(email.encode()).hexdigest()}"
    cache.add(key, 0, timeout=3600)
    try:
        asked = cache.incr(key)
    except ValueError:  # The counter expired in between: this is the first request of a new hour.
        asked = 1
    if asked <= EMAILS_PER_HOUR:
        send_reset_email.enqueue(email)


@task
def send_reset_email(email: str) -> None:
    """Send the reset link. The token is made here, so it is never written to the task queue."""
    user = User.objects.filter(email=email, is_active=True).first()
    if user is None:
        return
    subject, body = TEXTS[normalize_language(user.preferred_language)]
    link = f"{settings.PUBLIC_WEB_URL}/reset-password?token={make_token(user)}"
    send_mail(
        subject=f"Maalem · {subject}",
        message=body.format(name=user.full_name, link=link),
        from_email=settings.DEFAULT_FROM_EMAIL,
        recipient_list=[user.email],
        fail_silently=False,
    )
