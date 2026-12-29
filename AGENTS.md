# AGENTS.md

Instructions for AI coding agents (and a quick reference for people) working on Maalem.
Read [CONTRIBUTING.md](CONTRIBUTING.md) for the human process; this file is the short,
precise version an agent needs before changing code.

## What this is

A marketplace to find, book and pay local service professionals, for all of Morocco (six
cities at launch, built to add more and other countries), in French, Arabic, English and Spanish. One Django API serves a
SvelteKit web app, a Flutter mobile app and third-party clients. See
[docs/architecture.md](docs/architecture.md) for the components and
[docs/tutorial/](docs/tutorial/README.md) for a hands-on tour, including a first change
through every layer.

```
apps/api/      Django 6.1 + Django Ninja, Python 3.14, uv, PostgreSQL     -> pytest, ruff, mypy
apps/web/      SvelteKit (Svelte 5), adapter-node, Node 26, pnpm 11       -> vitest, eslint, prettier, svelte-check
apps/mobile/   Flutter 3.50, Dart 3.14, Android and iOS                    -> flutter test, flutter analyze, dart format
examples/      book-a-pro: a typed TypeScript client of the API            -> tsc
openapi/       openapi.json, generated from the API; clients' types are generated from it
brand/         logo files, the source of every icon
docs/          architecture, brand, scaling, configuration, deployment, development, api, tutorial
docs/site/     the website on GitHub Pages: the pitch in four languages, technical pages in English (README.md there)
```

## Commands

Run from the repository root. CI runs the same targets.

```sh
make install                 # every app's dependencies
make lint typecheck test     # what CI checks; run before every commit
make format                  # fix formatting everywhere
make openapi                 # after any API change: export the schema, regenerate client types
make up && make seed         # whole stack on http://localhost:8080, with demo data
```

Per app: `make api-test`, `make web-test`, `make mobile-test`, `make api-lint`, and so on
(`make help` lists them). API tests need PostgreSQL:

```sh
docker run -d --name maalem-postgres -p 5432:5432 \
  -e POSTGRES_USER=maalem -e POSTGRES_PASSWORD=maalem postgres:19-alpine
cd apps/api && MAALEM_ENV=test uv run pytest -k booking
```

## Rules that matter here

**Money.** Amounts are integers in centimes of MAD (`25000` is 250 dirhams). Never use
floats for money; use `core/money.py`. Fees come from `FeePolicy` rows, not constants.

**Where code goes in the API.** Business rules live in each Django app's `services.py`.
`api.py` validates input, checks who is asking and calls a service. Booking status changes
go through `bookings.services.transition()` only. Payments are confirmed only by the
gateway's signed callback, never by a redirect.

**API changes.** Keep `/api/v1` backwards compatible: add fields and endpoints, do not
rename or remove them. Give every endpoint a `summary` and a docstring (it becomes the
OpenAPI description). Errors are `ApiError(code, detail)` with a stable snake_case `code`.
Then run `make openapi` and commit `openapi/openapi.json`,
`apps/web/src/lib/api/schema.ts` and `examples/book-a-pro/src/schema.d.ts`; CI fails if they
drift.

**Four languages.** Any text a user sees exists in French (the reference), Arabic, English
and Spanish: `apps/web/src/lib/i18n/{fr,ar,en,es}.ts`, `apps/mobile/lib/l10n/app_{fr,ar,en,es}.arb`,
and the `_fr`/`_ar`/`_en`/`_es` fields and notification templates in the API. Layouts must
work right to left. Text that people write (bios, reviews, messages) keeps its own direction:
`dir="auto"` on the web, `contentDirection()` in the app.

**Brand.** Logo files are in `brand/`; colours and type are in `apps/web/src/app.css` and
`apps/mobile/lib/theme.dart`, with the same values. [docs/brand.md](docs/brand.md) has the rules.

**Cities are data.** Never hard-code a city: the API's `/cities` lists them, each with its
country and time zone, and `DEFAULT_CITY` names the one to start from.

**Web app.** The browser never sees API tokens: server code (`+page.server.ts`, form
actions) calls the API through `locals.api`. Pages work without JavaScript. A page that
customers and professionals share is written once in `lib/views/`, with its server part in
`lib/server/views/`.

**Database.** Add a migration for every model change (`uv run python manage.py
makemigrations`), never edit an applied one, and keep migrations backwards compatible with
the running version (add nullable columns first, backfill, then tighten).

**Configuration.** Settings come from environment variables. A new variable goes in
`config/settings.py` with a safe default, in `docs/configuration.md`, and in
`docker-compose.yml` if the stack needs it. The `.env.example` files stay minimal: add it there
only when most people must set it.

**Tests.** New behaviour comes with tests: pytest for the API (coverage stays above 85%),
Vitest for web logic, widget tests for the mobile app. Tests make no calls to outside
services.

**Never commit** secrets, real personal data, `.env` files, keystores or signing keys.
Demo data is fictional (`@demo.maalem.ma`).

## How to add common things

- **An API endpoint:** a service function in `<app>/services.py` (the rule), a route in
  `<app>/api.py` with `summary=` and a docstring, schemas in `<app>/schemas.py`, a test in
  `apps/api/tests/`. New routers are mounted in `apps/api/config/api.py`. Then `make openapi`.
- **A model field:** edit `<app>/models.py`, `uv run python manage.py makemigrations`, expose
  it in a schema if clients need it, test it.
- **A web page:** in the space it belongs to, `(site)`, `(workspace)/pro` or `(workspace)/staff`, a
  `+page.server.ts` (load data and form actions through `locals.api`) and a `+page.svelte`; texts in `i18n/{fr,ar,en,es}.ts`.
- **A staff action:** a rule in the app it belongs to, a route in `maalem/backoffice/` that calls
  `services.record(…)` in the same transaction, a text under `staff.did` in the web dictionaries, and a
  `FormDialog` that says what will happen. On the web only: the mobile app has no staff pages.
- **A mobile screen:** `apps/mobile/lib/ui/screens/`, its route in `lib/routing/router.dart`, API
  calls in `lib/api/maalem_api.dart`, texts in `lib/l10n/app_{fr,ar}.arb`, a widget test.
- **A setting:** see Configuration above.

The [tutorial's chapter 3](docs/tutorial/03-your-first-change.md) walks through a complete
small feature (test, schema, view, generated types, page, translations).

## Never

- Add a dependency whose licence conflicts with the AGPL or with selling a commercial licence. MIT, BSD,
  ISC, Apache-2.0, MPL-2.0 and LGPL are fine; GPL, AGPL and non-commercial ones are not.
- Commit secrets, `.env` files, keystores or real personal data.
- Edit a migration that was already merged; add a new one.
- Skip, delete or weaken a test to make CI pass.
- Rename or remove an API field, route, environment variable or setting without a migration
  path and a "Breaking" line in the changelog.
- Use floats for money, or confirm a payment anywhere but the gateway's signed callback.
- Hand-edit generated files (`openapi/openapi.json`, `schema.ts`, `schema.d.ts`,
  `app_localizations.dart`); regenerate them.

## Style

- Python: Ruff (format and lint, line length 110), type hints everywhere, mypy clean. Docstrings on public
  functions, models and endpoints.
- TypeScript and Svelte: Prettier (tabs, single quotes, width 100), ESLint, strict types.
- Dart: `dart format` (width 120), `flutter analyze` clean.
- Commits: [Conventional Commits](https://www.conventionalcommits.org/), imperative, scoped
  (`feat(api): …`, `fix(web): …`, `docs: …`).
- Branches: `main` is the only long-lived branch. Branch from it, open pull requests into it.

## Before you open a pull request

1. `make lint typecheck test` passes.
2. `make openapi` was run if the API changed, and the generated files are committed.
3. User-visible text exists in all four languages, and the layout works in Arabic.
4. `CHANGELOG.md` has a line under "Unreleased" for anything users or deployers notice.
5. The description follows [the pull request template](.github/PULL_REQUEST_TEMPLATE.md):
   before and after, what changed, how it was tested.

## Where to look

| Question | Start here |
| --- | --- |
| How does a booking move from request to payout? | `apps/api/maalem/bookings/services.py`, [docs/architecture.md](docs/architecture.md) |
| How are prices and fees computed? | `apps/api/maalem/payments/fees.py` |
| Which slots are free? | `apps/api/maalem/providers/availability.py` |
| How do emails and pushes go out? | `apps/api/maalem/notifications/` |
| How does the web app call the API? | `apps/web/src/lib/server/api.ts` |
| How does the mobile app call the API? | `apps/mobile/lib/api/` |
| Every setting | [docs/configuration.md](docs/configuration.md) |
| How it scales and where to host it | [docs/scaling.md](docs/scaling.md) |
