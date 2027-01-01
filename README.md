<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="brand/logo-dark.svg">
    <img src="brand/logo.svg" alt="Maalem" height="64">
  </picture>
</h1>

**Marketplace to find, book, and pay local service professionals.**

Customers find independent professionals (plumbers, electricians, cleaners, painters…) in
their city, book them and pay online; professionals manage their requests, hours and
earnings. Built for all of Morocco, with six cities at launch and room to grow abroad, in
French, Arabic, English and Spanish, on the web, Android and iOS. Free and open source.

**[Visit the project website](https://usmhic.github.io/maalem/)** for the pitch in four languages.
Its [technical pages](https://usmhic.github.io/maalem/tech/), in English, cover the architecture, every
guide, and [how to start with an AI coding assistant](https://usmhic.github.io/maalem/ai/).

[![CI](https://github.com/usmhic/maalem/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/usmhic/maalem/actions/workflows/ci.yml)
[![License: AGPL-3.0-or-later](https://img.shields.io/badge/license-AGPL--3.0--or--later-blue.svg)](LICENSE)

| Web | Mobile | Arabic, right to left |
| --- | --- | --- |
| ![Home page: search by service and city, and the six cities served](docs/images/web/01-home.png) | ![Home screen of the mobile app with the cities served](docs/images/mobile/01-home.png) | ![Home page in Arabic](docs/images/web/09-home-ar.png) |
| ![The back office: what is waiting, and the last thirty days](docs/images/web/16-staff-en.png) | ![The app asks what brings you: find a professional, or offer your services](docs/images/mobile/13-welcome.png) | ![Bookings in the back office, with search and filters](docs/images/web/17-staff-bookings-en.png) |
| ![Searching professionals in Marrakesh, in English](docs/images/web/13-search-city-en.png) | ![A professional's page in the app, in Spanish](docs/images/mobile/09-provider-es.png) | ![Professional dashboard in Arabic](docs/images/web/11-pro-dashboard-ar.png) |

More screenshots: [web](docs/images/web) (17) and [mobile](docs/images/mobile) (13), taken
from the demo data by [tools/screenshots](tools/screenshots/web.mjs) and
[the app's screenshot test](apps/mobile/tool/screenshots/screenshots_test.dart).

## Features

- **Customers** search professionals by service, city, district, price and rating, see their
  services, reviews and free slots, book a visit or a consultation, pay online, message the
  professional, follow the booking, leave a review and open a dispute.
- **Professionals** open their profile in a minute, complete it step by step, publish fixed, hourly, per m² or on-quote services,
  set weekly hours and time off, accept or decline requests, send quotes, and follow their
  earnings and payouts.
- **Staff** run the platform from a back office on the web: figures of the month, new profiles to
  approve, accounts to suspend or restore, bookings, disputes, transfers and refunds, reviews,
  cities and districts, trades, fees, and a log of what the team did. See
  [running the platform](docs/administration.md).
- **A space for each**: customers use the site, professionals and staff get a workspace with its own
  menu, and everyone lands in theirs after signing in.
- **Payments** through the CMI gateway used by Moroccan banks, or a sandbox gateway for
  development and staging. Fees and commissions come from rules edited in the back office.
- **All of Morocco**: Casablanca, Rabat, Marrakech, Tangier, Fès and Agadir at launch, each
  with its districts. Cities are data with their own country and time zone, so a new city,
  or a first one abroad, needs no code ([how](docs/scaling.md#beyond-morocco)).
- **Four languages**: French, Arabic (right to left), English and Spanish, on every client
  and in the API's names and notifications.
- **One identity**: a logo, work-clothes blue and folding-rule yellow, and the IBM Plex Sans
  family in Latin and Arabic, shared by the web and mobile apps, with text contrast of at
  least 4.5:1. See [the brand guide](docs/brand.md).
- **One API** (OpenAPI 3) shared by the web app, the mobile app and third-party clients.

## Quick start with Docker

You need Docker with Compose v2.

```sh
git clone https://github.com/usmhic/maalem.git
cd maalem
docker compose up --build
```

Open <http://localhost:8080>. The stack runs PostgreSQL, Redis, the API with its task
worker and scheduler, the web app and Caddy as the single entry point. To load demo
accounts, professionals and bookings, in another terminal:

```sh
docker compose run --rm api python manage.py seed_demo
```

Every demo account uses the password `maalem-demo`:

| Account | Role |
| --- | --- |
| `amina@demo.maalem.ma`, `omar@demo.maalem.ma` | Customers |
| `youssef.plombier@demo.maalem.ma`, `karim.elec@demo.maalem.ma`, `hamid.peinture@demo.maalem.ma` | Professionals in Tangier |
| `rachid.froid@`, `nadia.jardins@`, `salma.clean@`, `driss.zellige@`, `ayoub.menuiserie@demo.maalem.ma` | Professionals in Casablanca, Rabat, Marrakech, Fès and Agadir |
| `leila@demo.maalem.ma`, `mehdi@demo.maalem.ma`, `sofia@demo.maalem.ma` | Customers with a month of bookings behind them |
| `samira.serrures@demo.maalem.ma` | Professional waiting for approval |
| `staff@demo.maalem.ma` | Staff: everyday work in the back office (`/staff`) |
| `admin@demo.maalem.ma` | Administrator: also cities, trades, fees and who is staff |

The demo uses the sandbox payment gateway, whose checkout page lets you approve or refuse
a payment. To run the stack on a server with a domain name and HTTPS, see
[docs/deployment.md](docs/deployment.md).

Two optional services start only when asked: `docker compose --profile mail up` adds a
mailbox that shows every email the platform sends, and `--profile backup` adds daily
database dumps. See [docs/scaling.md](docs/scaling.md#optional-services-in-this-repository).

## Local development

| Tool | Version | For |
| --- | --- | --- |
| Python and [uv](https://docs.astral.sh/uv/) | 3.14, uv 0.11+ | API |
| PostgreSQL | 19 | API (Redis is optional) |
| Node.js and pnpm | 26 (`.nvmrc`), pnpm 11 | Web app, example |
| Flutter | 3.50 (Dart 3.14), JDK 21 for Android | Mobile app |

```sh
make install      # every app's dependencies
docker run -d --name maalem-postgres -p 5432:5432 \
  -e POSTGRES_USER=maalem -e POSTGRES_PASSWORD=maalem postgres:19-alpine   # or your own PostgreSQL
```

Then, each in its own terminal from the repository root:

```sh
cd apps/api && cp .env.example .env
uv run python manage.py migrate && uv run python manage.py seed_demo
uv run python manage.py runserver          # API on http://localhost:8000/api/v1/docs
```

```sh
cd apps/web && cp .env.example .env
pnpm dev                                   # web app on http://localhost:5173
```

```sh
cd apps/mobile && cp .env.example .env     # API_URL for the Android emulator
flutter run --dart-define-from-file=.env
```

The same checks as CI, from the repository root:

```sh
make lint typecheck test build
```

`make help` lists every target. [docs/development.md](docs/development.md) covers the
workflow in detail: database for tests, regenerating the OpenAPI types, mobile fixtures
and screenshots.

## Project structure

```
apps/
  api/           Django 6.1 + Django Ninja API, admin, payment pages, background tasks
  web/           SvelteKit web app (server-rendered, works without JavaScript)
  mobile/        Flutter app for Android and iOS
examples/
  book-a-pro/    Typed TypeScript client that books a professional through the API
openapi/         openapi.json, exported from the API; the clients' types are generated from it
deploy/          Caddyfile for the reverse proxy in docker-compose.yml
docs/            Tutorial, architecture, scaling, configuration, deployment, development and API guides
tools/           Maintenance scripts (web screenshots)
.github/         CI and release workflows, Dependabot, issue and pull request templates
AGENTS.md        Commands, rules and code map for AI coding agents (CLAUDE.md points to it)
```

## Configuration

Settings come from environment variables. Each app has a short `.env.example` to copy
to `.env` for local development ([API](apps/api/.env.example), [web](apps/web/.env.example),
[mobile](apps/mobile/.env.example)), and Docker Compose reads a root `.env` that starts
from [.env.example](.env.example). Every variable is listed in
[docs/configuration.md](docs/configuration.md).

## Documentation

Everything below is also on the [project website](https://usmhic.github.io/maalem/), built from
this repository by [docs/site](docs/site/README.md).

- [Tutorial](docs/tutorial/README.md): run the platform, follow one booking, make your first change
- [Architecture](docs/architecture.md): components, booking and payment flow, languages, cities, key decisions
- [Scaling and hosting](docs/scaling.md): growth stages, where each service runs, costs, going beyond Morocco
- [Brand](docs/brand.md): logo, colours, type and how to use them
- [Configuration](docs/configuration.md): every environment variable
- [Deployment](docs/deployment.md): Docker images, Compose on a server, backups, upgrades
- [Running the platform](docs/administration.md): the back office, page by page, and what each decision does
- [Development](docs/development.md): setup, checks, tests, generated files
- [API](docs/api.md): authentication, errors, money, using the OpenAPI schema
- [Mobile app](apps/mobile/README.md): running, building and signing the Android and iOS apps
- [Changelog](CHANGELOG.md)

## Contributing, security and license

Contributions are welcome: start with the [tutorial](docs/tutorial/README.md), then read
[CONTRIBUTING.md](CONTRIBUTING.md) and the [code of conduct](CODE_OF_CONDUCT.md). Working
with an AI coding agent? Point it at [AGENTS.md](AGENTS.md).

Please report vulnerabilities privately as
[SECURITY.md](SECURITY.md) explains.

Maalem is free software under the [GNU Affero General Public License v3.0 or later](LICENSE), for
businesses too. To keep your changes private or build it into a closed product, you need a
[commercial licence](LICENSING.md).
If you run a modified version as a service, you must offer its source code to its users.

## Built with

[Django](https://www.djangoproject.com/) and [Django Ninja](https://django-ninja.dev/),
[PostgreSQL](https://www.postgresql.org/), [SvelteKit](https://svelte.dev/docs/kit),
[Flutter](https://flutter.dev/), [Caddy](https://caddyserver.com/) and
[Mailpit](https://mailpit.axllent.org/), [Lucide](https://lucide.dev/) icons (ISC License)
and the [IBM Plex Sans](https://github.com/IBM/plex) typefaces (SIL Open Font License).
Thank you to everyone who maintains them.
