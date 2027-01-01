# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

First public version.

### Breaking

- The Docker Compose stack runs PostgreSQL 19 instead of 17, on a new `postgres19` volume.
  A server already running the stack keeps its data in the old `postgres` volume; move it
  with a dump and a restore as [docs/deployment.md](docs/deployment.md#upgrading-postgresql)
  shows.
- Node.js 26 is required for the web app and the example (`.nvmrc`, `engines`, images).

### Changed

- A paid commercial licence is available for those who cannot follow the AGPL, which stays the open
  source licence. See [LICENSING.md](LICENSING.md). Contributors accept a short [agreement](CLA.md).
- Every page of the web app was reviewed on phones, tablets and wide screens, in French and
  Arabic. Search shows the main fields first and keeps the others behind "More filters"; a
  booking shows its price and what to do next right after its details; times are grouped by day;
  the professional's hours take one line per day; buttons, links and fields are easier to tap.
- The mobile app follows each phone's own style: Cupertino tab bar, search box, segments, date wheel,
  switches and questions on an iPhone, Material 3 on Android, with haptics on both. Lists open in a
  sheet, with a search box when they are long, and the city has its own button next to the trades.
- Mobile: a tap beside a field or a scroll puts the keyboard away, its key goes from one field to the
  next, bookings change list with segments on an iPhone, and quiet buttons wear the brand's light blue.
- The menu works without JavaScript, and the footer stays at the bottom of short pages.

- Mobile: every screen fits small phones, phones on their side and tablets. Where there is room, tabs move to
  the side under the logo, cards sit side by side and long pages take two columns.
- Mobile: badges, notices, stars and errors have their own colours at night, easier to read. The icon has dark
  and tinted versions on iPhone, follows the phone's shape and theme on Android, and the app starts on the
  logo instead of a white page.
- Mobile: the app only talks to an `https` API, except to the developer's own computer. A build with a plain
  `http` address for a server stops when it opens. The session is no longer part of a phone's backup.

### Fixed

- Mobile: the button to ask for a transfer can be read when it is not available yet.
- Mobile: a server in trouble while a session is renewed no longer signs people out, and an answer that stalls
  halfway is given up like one that never came.
- Mobile: when the answer to a booking request gets lost on a bad connection, the app opens the booking
  that was made, instead of showing an error and then calling the time taken.
- Mobile: an app opened without signal finds the account again when it comes back to the front, instead
  of looking signed out. The language picker shows the language just chosen, the booking page its title
  right away, and the clock and battery are white on the blue home page. Counts follow each language's plural ("1 job", not "1 jobs").
- Mobile: phone numbers no longer read backwards in Arabic.
- Signing in, signing up, refreshing a session and sending messages shared one rate limit, so using
  one could block another. Each now has its own.
- Form errors name the field in the reader's language.
- Values that a database column cannot hold (a number too large, a NUL character) return a 422
  error instead of a server error.
- Sending `null` for the districts of a professional profile, or a malformed picture upload, no longer
  causes a server error.
- The OpenAPI schema describes the error every endpoint can return.
- A customer whose session was refreshed by two requests at the same time was signed out. The web
  app now refreshes once, and only signs people out when the API refuses the session.
- Sign-in limits counted all web visitors as one. The web app now passes on the visitor's address
  (`ADDRESS_HEADER`, set in Docker Compose).
- Payment, quote and booking statuses that showed as codes are translated, and counts follow each
  language's plural rules.

### Added

- A back office where the team does everything on the web: figures of the last thirty days, profiles to
  approve or refuse with a reason, accounts to suspend or restore, bookings to look up or cancel,
  disputes, transfers and refunds to confirm, reviews to hide, cities, districts, trades and fees to
  change, and a log of who did what. Administrators choose who is staff.
  [A guide](docs/administration.md) says what each decision does.
- A workspace for professionals, with its own menu on the side, and their bookings, messages and
  notifications inside it. Everyone lands in their own space after signing in.
- The mobile app comes in two versions, one for customers and one for professionals, each with its own
  tabs. It asks which one people need the first time, and a professional changes in their account.
- Signing up asks whether you look for a professional or are one, and in which city. A new professional
  gives the essentials in a minute and completes the rest from a list of steps.
- A professional whose profile is refused reads why, corrects it and sends it again. Refused transfers and
  suspended profiles are explained by a notification too.
- The demo data covers a month of bookings, a dispute, a transfer to make and a profile to approve.
- On GitHub, a robot books a professional with the real app on an iPhone simulator and an Android
  emulator each time the app changes on `main`, and keeps the pictures.
- "Forgot your password?" in the web and mobile apps: an email in the user's language with a link
  that sets a new password. The link works once, for an hour, and signs out every device.
- A brand identity shared by the web and mobile apps: a folding-rule logo in Latin and Arabic
  lettering (`brand/`), work-clothes blue with a yellow accent, the IBM Plex Sans family in both
  scripts, line icons for services instead of emoji, a sharing picture, and a guide in
  `docs/brand.md`.
- A project website (`docs/site/`), published to GitHub Pages by a workflow each time it changes on
  `main`: a business pitch in French, English, Arabic and Spanish with its own titles, layout and
  link previews, then technical pages in English with the architecture, the guides, the API
  reference, how to contribute and how to start with an AI coding assistant.
- API (Django 6.1, Django Ninja): accounts, professionals and their services, hours and
  time off, search, bookings with quotes, payments through CMI or a sandbox gateway, fee
  policies, earnings and payouts, reviews, messages, notifications, disputes and a back
  office. OpenAPI schema in `openapi/openapi.json`.
- Web app (SvelteKit) for customers, professionals and staff.
- Mobile app (Flutter) for Android and iOS, with the customer and professional features of
  the web app.
- Four languages on every client and in the API: French, Arabic (right to left), English and
  Spanish, with a language menu on the web and a picker in the app.
- Six Moroccan cities with their districts: Casablanca, Rabat, Marrakech, Tangier, Fès and
  Agadir. Customers search by city and professionals sign up in theirs; every city records
  its country and time zone, and `DEFAULT_CITY` sets the city to start from.
- Demo data: `manage.py seed_demo` creates accounts, professionals in six cities, bookings
  in every stage, payments, messages and a review.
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
- A minimal `.env.example` for Docker Compose and for each app, with only what you are likely to
  set (every variable is in `docs/configuration.md`), the mobile one for
  `flutter run --dart-define-from-file=.env`.
- One app icon and favicon for every client, drawn from `brand/`.
- Optional Docker Compose services: Mailpit (`--profile mail`) to read every email sent, and
  daily database dumps (`--profile backup`).
- Optional error tracking for the API with Sentry or GlitchTip (`SENTRY_DSN`).
- A scaling and hosting guide (`docs/scaling.md`), including what a first country beyond
  Morocco needs, a hands-on tutorial (`docs/tutorial/`), and `AGENTS.md` for AI coding agents.
- Screenshots of the web and mobile apps in all four languages, and the script that takes
  the web ones (`tools/screenshots`).

[Unreleased]: https://github.com/usmhic/maalem/commits/main
