"""Django settings for the Maalem API.

Configuration follows the twelve-factor approach: every deployment-specific value
comes from environment variables (see ``docs/configuration.md``). ``MAALEM_ENV`` selects
the environment profile: ``development``, ``test``, ``staging`` or ``production``.
"""

from __future__ import annotations

from datetime import timedelta
from pathlib import Path
from typing import Any

import environ
from django.core.exceptions import ImproperlyConfigured

BASE_DIR = Path(__file__).resolve().parent.parent

env = environ.Env()
_dotenv = BASE_DIR / ".env"
if _dotenv.exists():
    environ.Env.read_env(str(_dotenv), overwrite=False)

MAALEM_ENV = env.str("MAALEM_ENV", default="development")
if MAALEM_ENV not in {"development", "test", "staging", "production"}:
    raise ImproperlyConfigured(f"Unknown MAALEM_ENV: {MAALEM_ENV}")
IS_DEPLOYED = MAALEM_ENV in {"staging", "production"}

DEBUG = env.bool("DJANGO_DEBUG", default=MAALEM_ENV == "development")

SECRET_KEY = env.str("DJANGO_SECRET_KEY", default="")
if not SECRET_KEY:
    if IS_DEPLOYED:
        raise ImproperlyConfigured("DJANGO_SECRET_KEY must be set in staging and production.")
    SECRET_KEY = "dev-only-insecure-secret-key-change-me-0123456789abcdef"

# The admin lives at a non-guessable path in deployed environments.
ADMIN_URL = env.str("DJANGO_ADMIN_URL", default="admin/")

ALLOWED_HOSTS = env.list("DJANGO_ALLOWED_HOSTS", default=["localhost", "127.0.0.1", "[::1]"])
# Loopback is always accepted so container health checks work behind any domain.
ALLOWED_HOSTS += [h for h in ("localhost", "127.0.0.1") if h not in ALLOWED_HOSTS]
CSRF_TRUSTED_ORIGINS = env.list("DJANGO_CSRF_TRUSTED_ORIGINS", default=[])

# Public URLs used to build links in emails, payment redirects and notifications.
PUBLIC_API_URL = env.str("PUBLIC_API_URL", default="http://localhost:8000").rstrip("/")
PUBLIC_WEB_URL = env.str("PUBLIC_WEB_URL", default="http://localhost:5173").rstrip("/")

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "corsheaders",
    "ninja",
    "django_tasks_db",
    "maalem.core",
    "maalem.geo",
    "maalem.accounts",
    "maalem.catalog",
    "maalem.providers",
    "maalem.bookings",
    "maalem.payments",
    "maalem.reviews",
    "maalem.messaging",
    "maalem.notifications",
    "maalem.disputes",
    "maalem.backoffice",
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "whitenoise.middleware.WhiteNoiseMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "corsheaders.middleware.CorsMiddleware",
    "django.middleware.locale.LocaleMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "config.urls"
WSGI_APPLICATION = "config.wsgi.application"
ASGI_APPLICATION = "config.asgi.application"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [BASE_DIR / "templates"],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

# --- Database -----------------------------------------------------------------
# PostgreSQL is the supported database. SQLite is accepted for quick local
# experiments only and is rejected in deployed environments.
DATABASES = {
    "default": env.db("DATABASE_URL", default="postgres://maalem:maalem@localhost:5432/maalem"),
}
DATABASES["default"]["CONN_MAX_AGE"] = env.int("DATABASE_CONN_MAX_AGE", default=60)
DATABASES["default"]["CONN_HEALTH_CHECKS"] = True
if IS_DEPLOYED and "postgresql" not in DATABASES["default"]["ENGINE"]:
    raise ImproperlyConfigured("Deployed environments must use PostgreSQL.")

DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"
AUTH_USER_MODEL = "accounts.User"

# --- Cache (used by throttling) ---------------------------------------------
REDIS_URL = env.str("REDIS_URL", default="")
if REDIS_URL:
    CACHES = {"default": {"BACKEND": "django.core.cache.backends.redis.RedisCache", "LOCATION": REDIS_URL}}
else:
    CACHES = {"default": {"BACKEND": "django.core.cache.backends.locmem.LocMemCache"}}

# --- Background tasks (Django's built-in tasks framework) -------------------
# Development and tests run tasks immediately; deployed environments store them
# in PostgreSQL and a dedicated `db_worker` process executes them.
TASKS_BACKEND = env.str(
    "TASKS_BACKEND",
    default=(
        "django_tasks_db.DatabaseBackend"
        if IS_DEPLOYED
        else "django.tasks.backends.immediate.ImmediateBackend"
    ),
)
TASKS = {"default": {"BACKEND": TASKS_BACKEND}}

# --- Authentication -----------------------------------------------------------
PASSWORD_RESET_TIMEOUT = 60 * 60  # Seconds a password reset link stays valid; the email says an hour.
PASSWORD_HASHERS = [
    "django.contrib.auth.hashers.Argon2PasswordHasher",
    "django.contrib.auth.hashers.PBKDF2PasswordHasher",
]
AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator", "OPTIONS": {"min_length": 8}},
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]

if MAALEM_ENV == "test":
    # Fast hashing keeps the test suite quick; never used outside tests.
    PASSWORD_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]

JWT_SECRET = env.str("JWT_SECRET", default=SECRET_KEY)
if IS_DEPLOYED and len(JWT_SECRET) < 32:
    raise ImproperlyConfigured("JWT_SECRET must be at least 32 characters.")
JWT_ISSUER = "maalem"
JWT_ACCESS_TTL = timedelta(minutes=env.int("JWT_ACCESS_TTL_MINUTES", default=15))
JWT_REFRESH_TTL = timedelta(days=env.int("JWT_REFRESH_TTL_DAYS", default=30))

# Number of trusted reverse proxies in front of the app (used for client IPs in throttling).
NINJA_NUM_PROXIES = env.int("NUM_PROXIES", default=None)

# --- Internationalisation -----------------------------------------------------
LANGUAGE_CODE = "fr"
LANGUAGES = [("fr", "Français"), ("ar", "العربية"), ("en", "English"), ("es", "Español")]
TIME_ZONE = "Africa/Casablanca"
USE_I18N = True
USE_TZ = True

# --- Static & media files -------------------------------------------------------
STATIC_URL = "static/"
STATIC_ROOT = BASE_DIR / "staticfiles"
MEDIA_URL = env.str("MEDIA_URL", default="/media/")
MEDIA_ROOT = Path(env.str("MEDIA_ROOT", default=str(BASE_DIR / "media")))

STORAGES: dict[str, dict[str, Any]] = {
    "default": {"BACKEND": "django.core.files.storage.FileSystemStorage"},
    "staticfiles": {
        "BACKEND": (
            "whitenoise.storage.CompressedManifestStaticFilesStorage"
            if IS_DEPLOYED
            else "django.contrib.staticfiles.storage.StaticFilesStorage"
        )
    },
}
# Any S3-compatible object store (Garage, MinIO, Ceph, Scaleway, OVH, AWS...).
S3_BUCKET = env.str("S3_BUCKET", default="")
if S3_BUCKET:
    STORAGES["default"] = {
        "BACKEND": "storages.backends.s3.S3Storage",
        "OPTIONS": {
            "bucket_name": S3_BUCKET,
            "endpoint_url": env.str("S3_ENDPOINT_URL", default="") or None,
            "region_name": env.str("S3_REGION", default="") or None,
            "access_key": env.str("S3_ACCESS_KEY_ID", default=""),
            "secret_key": env.str("S3_SECRET_ACCESS_KEY", default=""),
            "custom_domain": env.str("S3_PUBLIC_DOMAIN", default="") or None,
            "querystring_auth": False,
            "file_overwrite": False,
            "default_acl": None,
        },
    }

FILE_UPLOAD_MAX_MEMORY_SIZE = 5 * 1024 * 1024
DATA_UPLOAD_MAX_MEMORY_SIZE = 6 * 1024 * 1024
MAX_IMAGE_UPLOAD_BYTES = 5 * 1024 * 1024

# --- CORS (only the mobile/web clients need it; the web app uses its own server) ---
CORS_ALLOWED_ORIGINS = env.list("CORS_ALLOWED_ORIGINS", default=["http://localhost:5173"])
CORS_URLS_REGEX = r"^/api/.*$"
CORS_ALLOW_CREDENTIALS = False

# --- Email ----------------------------------------------------------------------
# EMAIL_URL examples: "smtp+tls://user:password@smtp.example.org:587", "consolemail://".
_email = env.email_url("EMAIL_URL", default="consolemail://")
_smtp = _email["EMAIL_BACKEND"].endswith(".smtp.EmailBackend")
MAILERS: dict[str, dict[str, Any]] = {
    "default": {
        "BACKEND": _email["EMAIL_BACKEND"],
        "OPTIONS": (
            {
                "host": _email.get("EMAIL_HOST", ""),
                "port": _email.get("EMAIL_PORT") or 25,
                "username": _email.get("EMAIL_HOST_USER", ""),
                "password": _email.get("EMAIL_HOST_PASSWORD", ""),
                "use_tls": bool(_email.get("EMAIL_USE_TLS")),
                "use_ssl": bool(_email.get("EMAIL_USE_SSL")),
                "timeout": 15,
            }
            if _smtp
            else {}
        ),
    }
}
DEFAULT_FROM_EMAIL = env.str("DEFAULT_FROM_EMAIL", default="Maalem <no-reply@maalem.ma>")
SERVER_EMAIL = DEFAULT_FROM_EMAIL

# --- Security hardening -----------------------------------------------------------
SESSION_COOKIE_HTTPONLY = True
CSRF_COOKIE_HTTPONLY = True
X_FRAME_OPTIONS = "DENY"
SECURE_CONTENT_TYPE_NOSNIFF = True
SECURE_REFERRER_POLICY = "same-origin"
if IS_DEPLOYED:
    SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
    SECURE_SSL_REDIRECT = env.bool("DJANGO_SECURE_SSL_REDIRECT", default=True)
    SECURE_REDIRECT_EXEMPT = [r"^health/"]
    SESSION_COOKIE_SECURE = True
    CSRF_COOKIE_SECURE = True
    SECURE_HSTS_SECONDS = env.int("DJANGO_HSTS_SECONDS", default=31536000)
    SECURE_HSTS_INCLUDE_SUBDOMAINS = True
    SECURE_HSTS_PRELOAD = True

LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {
        "plain": {"format": "%(asctime)s %(levelname)s %(name)s %(message)s"},
    },
    "handlers": {"console": {"class": "logging.StreamHandler", "formatter": "plain"}},
    "root": {"handlers": ["console"], "level": env.str("LOG_LEVEL", default="INFO")},
    "loggers": {"django.db.backends": {"level": "WARNING"}},
}

# --- Error tracking (optional) ---------------------------------------------------
# Any Sentry-compatible service: Sentry, or a self-hosted GlitchTip. Personal data
# (user details, request bodies, cookies) is not sent.
SENTRY_DSN = env.str("SENTRY_DSN", default="")
if SENTRY_DSN:
    import sentry_sdk

    sentry_sdk.init(
        dsn=SENTRY_DSN,
        environment=MAALEM_ENV,
        data_collection={
            "user_info": False,
            "cookies": {"mode": "off"},
            "http_bodies": [],
            "stack_frame_variables": False,
        },
        traces_sample_rate=env.float("SENTRY_TRACES_SAMPLE_RATE", default=0.0),
    )

# --- Marketplace rules ----------------------------------------------------------
# Money is stored as integer centimes of Moroccan dirham (MAD).
CURRENCY = "MAD"
# The city new accounts start in and clients show first; people can change theirs.
DEFAULT_CITY_SLUG = env.str("DEFAULT_CITY", default="casablanca")
BOOKING_MIN_LEAD_MINUTES = env.int("BOOKING_MIN_LEAD_MINUTES", default=120)
BOOKING_MAX_ADVANCE_DAYS = env.int("BOOKING_MAX_ADVANCE_DAYS", default=60)
BOOKING_RESPONSE_HOURS = env.int("BOOKING_RESPONSE_HOURS", default=24)
BOOKING_PAYMENT_HOURS = env.int("BOOKING_PAYMENT_HOURS", default=24)
SLOT_STEP_MINUTES = 30
PAYOUT_MINIMUM_AMOUNT = env.int("PAYOUT_MINIMUM_AMOUNT", default=10000)  # 100 MAD

# --- Payments ---------------------------------------------------------------------
# Comma-separated list of enabled gateways; the first one is the default.
PAYMENT_GATEWAYS = env.list("PAYMENT_GATEWAYS", default=["sandbox"])
if MAALEM_ENV == "production" and "sandbox" in PAYMENT_GATEWAYS:
    raise ImproperlyConfigured("The sandbox payment gateway cannot be enabled in production.")
CMI_CLIENT_ID = env.str("CMI_CLIENT_ID", default="")
CMI_STORE_KEY = env.str("CMI_STORE_KEY", default="")
CMI_GATEWAY_URL = env.str("CMI_GATEWAY_URL", default="https://testpayment.cmi.co.ma/fim/est3Dgate")
if "cmi" in PAYMENT_GATEWAYS and not (CMI_CLIENT_ID and CMI_STORE_KEY):
    raise ImproperlyConfigured(
        "CMI_CLIENT_ID and CMI_STORE_KEY are required when the CMI gateway is enabled."
    )
CHECKOUT_LINK_MAX_AGE = 60 * 60  # seconds
