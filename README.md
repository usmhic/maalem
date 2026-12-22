# Maalem

A local services marketplace for Tangier: customers find independent professionals
(plumbers, electricians, cleaners, painters…), book them and pay online; professionals
manage their requests, hours and earnings. In French and Arabic, on the web, Android and iOS.

[![CI](https://github.com/usmhic/maalem/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/usmhic/maalem/actions/workflows/ci.yml)
[![License: AGPL-3.0-or-later](https://img.shields.io/badge/license-AGPL--3.0--or--later-blue.svg)](LICENSE)

| Web | Mobile | Arabic |
| --- | --- | --- |
| ![Search for a professional on the web](docs/images/web/02-search.png) | ![Home screen of the mobile app](docs/images/mobile/01-home.png) | ![Home page in Arabic, right to left](docs/images/web/09-home-ar.png) |
| ![A booking awaiting the professional's visit](docs/images/web/06-booking.png) | ![Paying for a booking in the mobile app](docs/images/mobile/04-booking-payment.png) | ![Professional dashboard in Arabic](docs/images/web/11-pro-dashboard-ar.png) |

More screenshots: [web](docs/images/web) and [mobile](docs/images/mobile).

## Features

- **Customers** search professionals by service, district, price and rating, see their
  services, reviews and free slots, book a visit or a consultation, pay online, message the
  professional, follow the booking, leave a review and open a dispute.
- **Professionals** go through onboarding, publish fixed, hourly, per m² or on-quote services,
  set weekly hours and time off, accept or decline requests, send quotes, and follow their
  earnings and payouts.
- **Staff** approve professionals, resolve disputes and pay out earnings from the back office
  and the Django admin.
- **Payments** through the CMI gateway used by Moroccan banks, or a sandbox gateway for
  development and staging. Fees and commissions come from policies editable in the admin.
- **Two languages**: French and Arabic, with right-to-left layouts, on every client.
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
| `youssef.plombier@demo.maalem.ma`, `karim.elec@demo.maalem.ma`, `salma.clean@demo.maalem.ma`, `hamid.peinture@demo.maalem.ma` | Professionals |
| `staff@demo.maalem.ma` | Staff (back office and `/admin/`) |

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
| PostgreSQL | 17 | API (Redis is optional) |
| Node.js and pnpm | 24 (`.nvmrc`), pnpm 11 | Web app, example |
| Flutter | 3.50 (Dart 3.14), JDK 21 for Android | Mobile app |

```sh
make install      # every app's dependencies
docker run -d --name maalem-postgres -p 5432:5432 \
  -e POSTGRES_USER=maalem -e POSTGRES_PASSWORD=maalem postgres:17-alpine   # or your own PostgreSQL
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
.github/         CI and release workflows, Dependabot, issue and pull request templates
AGENTS.md        Commands, rules and code map for AI coding agents (CLAUDE.md points to it)
```

## Configuration

Settings come from environment variables. Each app has a commented `.env.example` to copy
to `.env` for local development ([API](apps/api/.env.example), [web](apps/web/.env.example),
[mobile](apps/mobile/.env.example)), and Docker Compose reads a root `.env` that starts
from [.env.example](.env.example). Every variable is listed in
[docs/configuration.md](docs/configuration.md).

## Documentation

- [Tutorial](docs/tutorial/README.md): run the platform, follow one booking, make your first change
- [Architecture](docs/architecture.md): components, booking and payment flow, key decisions
- [Scaling and hosting](docs/scaling.md): growth stages, where each service runs, costs, optional services
- [Configuration](docs/configuration.md): every environment variable
- [Deployment](docs/deployment.md): Docker images, Compose on a server, backups, upgrades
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

Maalem is free software under the [GNU Affero General Public License v3.0 or later](LICENSE).
If you run a modified version as a service, you must offer its source code to its users.
