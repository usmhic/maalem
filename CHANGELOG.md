# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

First public version.

### Added

- API (Django 6.1, Django Ninja): accounts, professionals and their services, hours and
  time off, search, bookings with quotes, payments through CMI or a sandbox gateway, fee
  policies, earnings and payouts, reviews, messages, notifications, disputes and a back
  office. OpenAPI schema in `openapi/openapi.json`.
- Web app (SvelteKit) for customers, professionals and staff, in French and Arabic.
- Mobile app (Flutter) for Android and iOS, with the customer and professional features of
  the web app, in French and Arabic.
- Demo data: `manage.py seed_demo` creates accounts, professionals, bookings in every
  stage, payments, messages and a review.
- Docker Compose stack with PostgreSQL, Redis, the API, its task worker and scheduler, the
  web app and Caddy (automatic HTTPS when a domain is set).
- Example client `examples/book-a-pro`, a typed TypeScript script that books a professional.
- CI for the API, web app, mobile app (Android build, iOS build on `main`), the example and
  the whole Docker stack; Docker images (`maalem-api`, `maalem-web`) published to GitHub
  Container Registry for every release (amd64 and arm64) and every push to `main`, with layer
  caching shared across workflows.
- Documentation: architecture, configuration, deployment, development and API guides.
- Every API endpoint is described in the OpenAPI schema, and the code is documented module
  by module.
- A commented `.env.example` for Docker Compose and for each app, the mobile one for
  `flutter run --dart-define-from-file=.env`.
- One app icon and favicon for every client, drawn from `docs/images/mark.svg`.
- Optional Docker Compose services: Mailpit (`--profile mail`) to read every email sent, and
  daily database dumps (`--profile backup`).
- Optional error tracking for the API with Sentry or GlitchTip (`SENTRY_DSN`).
- A scaling and hosting guide (`docs/scaling.md`), a hands-on tutorial (`docs/tutorial.md`),
  and `AGENTS.md` for AI coding agents.

[Unreleased]: https://github.com/usmhic/maalem/commits/main
