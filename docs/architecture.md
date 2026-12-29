# Architecture

Maalem is one API with three kinds of clients: the web app, the mobile app, and anything
else that speaks HTTP (see [examples/book-a-pro](../examples/book-a-pro)).

```
                        ┌──────────────────────────── Caddy (deploy/Caddyfile) ───────────────────────────┐
 Browser ──── HTTPS ───▶│ /api/*  /pay/*  /health/  /static/*  /<admin>/  ─▶ api      /media/* ─▶ media volume │
                        │ everything else                                ─▶ web                              │
                        └────────────────────────────────────────────────────────────────────────────────────┘
 Android / iOS app ─── HTTPS /api/v1 ───▶ api

 web (SvelteKit server) ── /api/v1 with the user's token ──▶ api ──▶ PostgreSQL
                                                              ├──▶ Redis (cache, throttling)
                                                              └──▶ S3-compatible storage (optional)
 worker   (manage.py db_worker)        runs queued tasks: emails, push notifications
 scheduler(manage.py run_maintenance)  expires stale requests, releases earnings
```

## Components

### API (`apps/api`)

Django 6.1 with [Django Ninja](https://django-ninja.dev/) for the JSON API, served by
Gunicorn. Django apps under `maalem/`:

| App             | Responsibility                                                                                                                      |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `core`          | Shared helpers: auth (JWT), errors, money, phone numbers, references, pagination, management commands                               |
| `geo`           | Cities (with country and time zone) and their districts                                                                             |
| `accounts`      | Users, sign-up, sign-in, password reset, refresh tokens, profile                                                                    |
| `catalog`       | Service categories                                                                                                                  |
| `providers`     | Professional profiles, services, portfolio, weekly hours, time off, availability                                                    |
| `bookings`      | Booking requests, their status machine, quotes, price estimates                                                                     |
| `payments`      | Fee policies, payments, gateways (CMI, sandbox), refunds, earnings, payouts                                                         |
| `reviews`       | Reviews and professionals' replies                                                                                                  |
| `messaging`     | Conversations between a customer and a professional                                                                                 |
| `notifications` | In-app notifications, emails, push devices and background tasks                                                                     |
| `disputes`      | Disputes on a booking, their messages and resolution                                                                                |
| `backoffice`    | Staff endpoints: figures, people, approvals, bookings, disputes, money, reviews, cities, trades, fees, and the log of staff actions |

Business rules live in each app's `services.py`; `api.py` modules only validate input,
check permissions and call services. This keeps the rules testable without HTTP and
shared between the API, the admin and management commands.

Other entry points:

- `/pay/…`: server-rendered checkout and gateway callback pages (CMI posts back here).
- `/<DJANGO_ADMIN_URL>`: the Django admin, for looking into the data. Everyday work, fees included, happens in the
  back office of the web app, which also writes the log.
- `/health/`: liveness and readiness, also checks the database.
- `/api/v1/docs`: interactive API documentation.

### Web app (`apps/web`)

SvelteKit (Svelte 5) with `adapter-node`. Its server is a backend-for-frontend: the
browser only talks to SvelteKit, which calls the API with the user's tokens kept in
`httpOnly` cookies. Pages use form actions, so they work without JavaScript. Types for
every API call are generated from `openapi/openapi.json`. See
[apps/web/README.md](../apps/web/README.md).

Each kind of user has their own space, all in the same app:

| Space    | Who                 | Frame                                             |
| -------- | ------------------- | ------------------------------------------------- |
| `/`      | Customers, visitors | The site: header, footer                          |
| `/pro`   | Professionals       | Workspace: a sidebar, a row of sections on phones |
| `/staff` | Staff               | The same workspace                                |

Signing in opens one's own space, and a page that two sides share (a booking, a dispute, messages)
exists in each and sends the other side to its own. Staff work on the web only: the mobile app has no
staff pages.

There are two levels of staff. Staff (`is_staff`) see everything and do the everyday work.
Administrators (`is_superuser`) also change cities, trades and fees, and choose who is staff. Every change
goes through a service of `backoffice`, which records who did it.

### Mobile app (`apps/mobile`)

Flutter for Android and iOS. It calls the API directly with a bearer token stored in the
platform's secure storage, and uses the same screen paths as the web app so a
notification's link opens the right screen. Payments open the API's checkout page in an
in-app browser. Customers and professionals each have their own version of the app, chosen by
`lib/state/view.dart` and asked on the first start; staff work on the web. It only talks to the API over HTTPS, and its screens adapt to small phones,
phones on their side and tablets. Its layers (`api`, `state`, `ui`, `routing`) only use the ones
below them, which a test checks. See [apps/mobile/README.md](../apps/mobile/README.md).

## Booking and payment flow

```
pending ──accept──▶ awaiting_payment ──pay──▶ confirmed ──start──▶ in_progress ──complete──▶ completed
   │  (free booking: accept ─────────────────▶ confirmed)                                     │
   ├─decline──▶ declined                                                                       └─dispute──▶ disputed
   ├─cancel───▶ cancelled (also from awaiting_payment and confirmed, with the refund rules)          │
   └─no answer / no payment in time──▶ expired                                     resolved ──▶ completed | refunded
```

1. A customer picks a service and a free slot. The API prices the request (`/bookings/estimate`)
   and creates a `pending` booking. On-quote services go through a `Quote` instead.
2. The professional accepts within `BOOKING_RESPONSE_HOURS`. Paid bookings move to
   `awaiting_payment`; the customer pays within `BOOKING_PAYMENT_HOURS`.
3. Payment starts on `/pay/<token>/`. The gateway confirms it with a signed callback; only
   then does the booking become `confirmed`. Redirects back to the app never confirm a payment.
4. When the payment succeeds, the professional's share is recorded as a held `Earning`.
   It becomes available once the job is completed and the customer confirms it, or the
   dispute window has passed. The professional then requests a payout, which staff mark
   as paid.
5. The scheduler (`run_maintenance`) expires unanswered or unpaid bookings and releases
   earnings whose dispute window is over.

Every status change goes through `bookings.services.transition`, which checks the allowed
transitions and records a `BookingEvent`, so each booking has a full history.

## Money and fees

All amounts are integers in centimes of Moroccan dirham (MAD). Floating point is never
used for money. A fee policy, chosen by city, category and booking kind, sets the customer
fee and the professional's commission:

```
customer pays       = professional's price + customer fee
professional earns  = professional's price - commission
```

Payments keep a snapshot of the policy they used, so changing a policy never alters past
payments. See `apps/api/maalem/payments/fees.py`.

## Languages and time

Maalem speaks **French** (the reference and the fallback), **Arabic**, **English** and
**Spanish**.

- The API returns names (categories, cities, districts) and notifications in the language of
  `Accept-Language`, and errors carry a stable `code` that the clients translate.
- The web app picks the `lang` cookie, else the browser's language; the language menu sets
  the cookie and the account page saves the choice. The mobile app follows the phone's
  language until the user picks one.
- Arabic is laid out right to left, with taller lines. Both scripts use the IBM Plex Sans
  family ([brand guide](brand.md)). Text people write (bios, reviews, messages) keeps the direction of its own
  letters, so a French bio reads correctly inside the Arabic layout.
- Times are stored in UTC and shown in the city's time zone (`Africa/Casablanca` for every
  Moroccan city).

To add a language: add its code to `SUPPORTED_LANGUAGES` (`maalem/core/i18n.py`),
`LANGUAGES` (settings) and the user's language choices, add `name_<code>` fields with a
migration, add the texts to `notifications/templates.py`, a dictionary in
`apps/web/src/lib/i18n/` and an `app_<code>.arb` in the mobile app. Tests check that every
dictionary has the same keys.

## Cities and countries

A city (`geo.City`) has a slug, names in each language, an ISO country code, a time zone,
coordinates and an `is_active` switch; its districts (`geo.District`) are where customers
want the job done and which professionals choose to serve. Clients never hard-code a
city: they read `GET /cities` and `GET /cities/{slug}/districts`, and `/config` names the
default city (`DEFAULT_CITY`, Casablanca unless set).

To open a city, add it with its districts in a data migration (see
`apps/api/maalem/geo/migrations/0006_morocco_cities.py`) or in the back office (**Cities**),
then open it. Searches, bookings and availability work in it at once. What a city in another
country still needs is in [scaling.md](scaling.md#beyond-morocco).

## Key decisions

- **One API for every client**, described by an OpenAPI schema checked into the repository.
  CI fails when the schema or the generated client types drift from the code.
- **PostgreSQL for everything stateful**, including the task queue (`django-tasks-db`), so
  a deployment needs no extra broker. Redis is only a cache and is optional.
- **A backend-for-frontend for the web app**, so tokens never reach browser JavaScript.
- **Payments confirmed only by the gateway's signed callback**, never by the browser.
- **Pluggable gateways, push and storage**: CMI and sandbox gateways, a logging push
  backend to replace with FCM, APNs or UnifiedPush, and any S3-compatible bucket for uploads.

## Growing

How this design scales from one server to many cities, where each service should be hosted,
what it costs, and which technologies we chose not to add yet: [scaling.md](scaling.md).
