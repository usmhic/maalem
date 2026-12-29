# Configuration

Every setting comes from environment variables. For local development, each app has a
short `.env.example` to copy to `.env`, with only what you are likely to set; every
other variable has a default and is listed here. Docker Compose reads the root `.env` (start from the root
[.env.example](../.env.example)) and passes the API its variables, as described at the end
of this page.

## API (`apps/api`)

`MAALEM_ENV` selects a profile. `development` and `test` are lenient; `staging` and
`production` are "deployed" profiles: they require secrets and PostgreSQL, store
background tasks in the database, and turn on the HTTPS security settings.

### General

| Variable | Default | Required | Meaning |
| --- | --- | --- | --- |
| `MAALEM_ENV` | `development` | | `development`, `test`, `staging` or `production`. Production refuses the sandbox payment gateway. |
| `DJANGO_DEBUG` | `true` in development | | Django debug mode. Never turn it on in a deployed profile. |
| `DJANGO_SECRET_KEY` | development-only key | staging, production | Django's signing key. Generate with `openssl rand -hex 32`. |
| `DJANGO_ADMIN_URL` | `admin/` | | Path of the Django admin, with a trailing slash. Use a hard-to-guess path on a public server. |
| `DJANGO_ALLOWED_HOSTS` | `localhost,127.0.0.1,[::1]` | staging, production | Comma-separated host names the API answers to. `localhost` and `127.0.0.1` are always added for health checks. |
| `DJANGO_CSRF_TRUSTED_ORIGINS` | empty | for the admin behind HTTPS | Comma-separated origins allowed to post forms (admin, checkout pages), e.g. `https://maalem.example.com`. |
| `PUBLIC_API_URL` | `http://localhost:8000` | staging, production | Public URL of the API, used in payment redirects and emails. |
| `PUBLIC_WEB_URL` | `http://localhost:5173` | staging, production | Public URL of the web app, used in links in emails and notifications. |
| `LOG_LEVEL` | `INFO` | | Root log level. |

### Database, cache and tasks

| Variable | Default | Required | Meaning |
| --- | --- | --- | --- |
| `DATABASE_URL` | `postgres://maalem:maalem@localhost:5432/maalem` | staging, production | PostgreSQL connection URL. Deployed profiles refuse other databases. |
| `DATABASE_CONN_MAX_AGE` | `60` | | Seconds a database connection is kept open. |
| `REDIS_URL` | empty (in-memory cache) | | Redis for the cache and request throttling. Recommended when more than one API process runs. |
| `TASKS_BACKEND` | immediate in development and test, `django_tasks_db.DatabaseBackend` when deployed | | Django tasks backend. With the database backend, run `python manage.py db_worker`. |

### Authentication

| Variable | Default | Required | Meaning |
| --- | --- | --- | --- |
| `JWT_SECRET` | `DJANGO_SECRET_KEY` | staging, production (32+ characters) | Key that signs access and refresh tokens. |
| `JWT_ACCESS_TTL_MINUTES` | `15` | | Lifetime of an access token. |
| `JWT_REFRESH_TTL_DAYS` | `30` | | Lifetime of a refresh token. |
| `NUM_PROXIES` | unset | behind a proxy | Number of trusted reverse proxies, so throttling sees the real client IP. `1` behind Caddy. |
| `CORS_ALLOWED_ORIGINS` | `http://localhost:5173` | | Comma-separated origins allowed to call `/api/` from a browser. The web app calls the API from its server, so it does not need CORS. |

### Files

| Variable | Default | Required | Meaning |
| --- | --- | --- | --- |
| `MEDIA_URL` | `/media/` | | URL prefix of uploaded files when they are stored on disk. |
| `MEDIA_ROOT` | `apps/api/media` (`/app/media` in the image) | | Folder for uploaded files. The API only serves it itself in debug mode; otherwise the reverse proxy does. |
| `S3_BUCKET` | empty (files on disk) | | Store uploads in this S3-compatible bucket instead. |
| `S3_ENDPOINT_URL` | empty | for non-AWS stores | Endpoint of the object store (Garage, MinIO, Scaleway, OVH…). |
| `S3_REGION` | empty | | Region of the bucket. |
| `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY` | empty | with `S3_BUCKET` | Credentials of the bucket. |
| `S3_PUBLIC_DOMAIN` | empty | | Public domain (CDN) that serves the bucket's files. |

Pictures are limited to 5 MB.

### Email

| Variable | Default | Required | Meaning |
| --- | --- | --- | --- |
| `EMAIL_URL` | `consolemail://` (printed to the logs) | in production | Mail server, e.g. `smtp+tls://user:password@smtp.example.org:587`. |
| `DEFAULT_FROM_EMAIL` | `Maalem <no-reply@maalem.ma>` | | Sender of emails. |

Links to reset a forgotten password are sent by email, so people cannot recover their account until
`EMAIL_URL` points to a mail server.

### Error tracking

| Variable | Default | Meaning |
| --- | --- | --- |
| `SENTRY_DSN` | empty (off) | Report errors to Sentry or a self-hosted GlitchTip. User details, cookies and request bodies are not sent. |
| `SENTRY_TRACES_SAMPLE_RATE` | `0.0` | Share of requests traced for performance, from `0.0` to `1.0`. |

### HTTPS

These apply to `staging` and `production` only.

| Variable | Default | Meaning |
| --- | --- | --- |
| `DJANGO_SECURE_SSL_REDIRECT` | `true` | Redirect HTTP to HTTPS. Set `false` when the reverse proxy already does it (as in Docker Compose). `/health/` is never redirected. |
| `DJANGO_HSTS_SECONDS` | `31536000` | `Strict-Transport-Security` max age. |

### Marketplace rules

| Variable | Default | Meaning |
| --- | --- | --- |
| `DEFAULT_CITY` | `casablanca` | Slug of the city new accounts start in and the apps show first. Cities themselves are data: see [Adding a city](architecture.md#cities-and-countries). |
| `BOOKING_MIN_LEAD_MINUTES` | `120` | How soon a booking can start, from now. |
| `BOOKING_MAX_ADVANCE_DAYS` | `60` | How far ahead customers can book. |
| `BOOKING_RESPONSE_HOURS` | `24` | Time a professional has to answer a request before it expires. |
| `BOOKING_PAYMENT_HOURS` | `24` | Time a customer has to pay an accepted booking before it expires. |
| `PAYOUT_MINIMUM_AMOUNT` | `10000` (100 MAD) | Smallest payout a professional can request, in centimes. |

Fees, commissions, the free cancellation delay and the dispute window are not environment
variables: they are fee rules, edited in the back office (**Fees**).

### Payments

| Variable | Default | Required | Meaning |
| --- | --- | --- | --- |
| `PAYMENT_GATEWAYS` | `sandbox` | | Comma-separated enabled gateways, the first being the default: `sandbox`, `cmi`. `production` refuses `sandbox`. |
| `CMI_CLIENT_ID` | empty | with `cmi` | Merchant ID given by CMI. |
| `CMI_STORE_KEY` | empty | with `cmi` | Store key given by CMI, used to sign requests and check callbacks. |
| `CMI_GATEWAY_URL` | CMI's test gateway | with `cmi` in production | CMI's payment page. Use the production URL CMI gives you. |

## Web app (`apps/web`)

| Variable | Default | Required | Meaning |
| --- | --- | --- | --- |
| `API_URL` | `http://localhost:8000` | yes | Base URL of the API, reached from the SvelteKit server (never from the browser). |
| `ORIGIN` | none | in production | Public origin of the web app, e.g. `https://maalem.example.com`. adapter-node uses it to check form submissions. |
| `PORT`, `HOST` | `3000`, `0.0.0.0` in the image | | Where the server listens. |
| `ADDRESS_HEADER` | none (`x-forwarded-for` in Compose) | behind a proxy | Header in which your proxy gives the visitor's address. The web app passes that address on to the API, which limits sign-ins per address. Set it only when a proxy you control writes the header. |
| `XFF_DEPTH` | `1` | | With `x-forwarded-for`: how many proxies you trust in front of the web app. |
| `BODY_SIZE_LIMIT` | `6M` in the image | | Largest request body, so 5 MB pictures can be uploaded. |

## Mobile app (`apps/mobile`)

Compiled into the app at build time, so never put secrets here. Copy
[apps/mobile/.env.example](../apps/mobile/.env.example) to `apps/mobile/.env` and pass it with
`--dart-define-from-file=.env`, or set each value with `--dart-define=NAME=value`:

| Name | Default | Meaning |
| --- | --- | --- |
| `API_URL` | `http://10.0.2.2:8000` | Base URL of the API. Must be `https`, except for the computer the app is developed on (`localhost`, `127.0.0.1`, `10.0.2.2`): the app refuses to start with any other address. |
| `WEB_URL` | `http://localhost:5173` | Public web app, for pages that only exist there. |

## Docker Compose (root `.env`)

`docker-compose.yml` sets the API's variables itself; these root variables change them:

| Variable | Default | Meaning |
| --- | --- | --- |
| `DJANGO_SECRET_KEY`, `JWT_SECRET`, `POSTGRES_PASSWORD` | local-only placeholders | Secrets. Set real ones (`openssl rand -hex 32`) before the stack is reachable by anyone else. |
| `DOMAIN` | empty (plain HTTP) | Domain name. When set, Caddy gets a TLS certificate for it and redirects to HTTPS. |
| `PUBLIC_URL` | `http://localhost:8080` | Public URL of the stack; becomes `PUBLIC_API_URL`, `PUBLIC_WEB_URL`, `ORIGIN` and the trusted origins. |
| `HTTP_PORT`, `HTTPS_PORT` | `8080`, `8443` | Ports published by Caddy. Use `80` and `443` on a server. |
| `MAALEM_ENV` | `staging` | API profile. `production` requires `PAYMENT_GATEWAYS=cmi`. |
| `DJANGO_ADMIN_URL` | `admin/` | Admin path; Caddy routes it to the API. |
| `PAYMENT_GATEWAYS`, `CMI_*` | `sandbox` | As above. |
| `EMAIL_URL`, `DEFAULT_FROM_EMAIL` | console | As above. |
| `S3_*` | empty | As above. |
| `LOG_LEVEL` | `INFO` | As above. |
| `SENTRY_DSN` | empty | As above. |
| `MAILPIT_PORT` | `8025` | With the `mail` profile, port of Mailpit's web page on this machine. |

The optional services (`mail`, `backup`) are described in [scaling.md](scaling.md#optional-services-in-this-repository).
