# Development

## Prerequisites

| Tool | Version | Used by |
| --- | --- | --- |
| Python | 3.14 (`apps/api/.python-version`) | API |
| [uv](https://docs.astral.sh/uv/) | 0.11 or newer | API |
| PostgreSQL | 19 | API and its tests |
| Node.js | 26 (`.nvmrc`) | Web app, example |
| pnpm | 11 (`packageManager` in `package.json`; `corepack enable` installs it) | Web app, example |
| Flutter | 3.50 (Dart 3.14) | Mobile app |
| JDK | 21 (Android Studio ships one) | Android builds |
| Docker with Compose v2 | recent | Full stack, images |
| GNU Make | any | Shortcuts below |

Redis is optional in development.

## First setup

```sh
make install
docker run -d --name maalem-postgres -p 5432:5432 \
  -e POSTGRES_USER=maalem -e POSTGRES_PASSWORD=maalem postgres:19-alpine
```

The API's defaults (`apps/api/.env.example`) expect that database:
`postgres://maalem:maalem@localhost:5432/maalem`.

```sh
cd apps/api
cp .env.example .env
uv run python manage.py migrate
uv run python manage.py seed_demo            # demo accounts, professionals, bookings
uv run python manage.py createsuperuser      # optional: your own administrator
uv run python manage.py runserver            # http://localhost:8000/api/v1/docs
```

In development, background tasks run immediately and emails are printed in the
`runserver` console. To run the periodic jobs once: `uv run python manage.py run_maintenance`.

```sh
cd apps/web
cp .env.example .env                          # API_URL=http://localhost:8000
pnpm dev                                      # http://localhost:5173
```

```sh
cd apps/mobile
cp .env.example .env                          # API_URL=http://10.0.2.2:8000 (Android emulator)
flutter run --dart-define-from-file=.env      # on the iOS simulator, set API_URL=http://localhost:8000
```

Every demo account's password is `maalem-demo` (see the [README](../README.md#quick-start-with-docker)).
`seed_demo --no-activity` skips the demo bookings, payments and messages.

## Checks

The root `Makefile` runs the same checks as CI. Each target exists for the whole
repository and per app (`api-`, `web-`, `mobile-`, `example-`):

| Command | What it does |
| --- | --- |
| `make lint` | Ruff, Prettier and ESLint, `dart format` check |
| `make format` | Formats everything |
| `make typecheck` | mypy, svelte-check, `flutter analyze`, the example's `tsc` |
| `make test` | pytest (with coverage, minimum 85%), Vitest, `flutter test` |
| `make build` | Web app build and Docker images |
| `make openapi` | Exports `openapi/openapi.json` and regenerates the clients' types |
| `make up`, `make seed`, `make down` | Full stack with Docker Compose |

### API tests

The tests need PostgreSQL; pytest-django creates and drops a `test_maalem` database. Set
`DATABASE_URL` if yours is elsewhere:

```sh
cd apps/api
MAALEM_ENV=test uv run pytest                    # everything
MAALEM_ENV=test uv run pytest tests/test_booking_flow.py -k cancel
```

Tests call the API through Django's test client with a real database. They never reach a
third party: the sandbox gateway stands in for CMI.

### Web tests

```sh
cd apps/web
pnpm test            # Vitest unit tests
pnpm check           # types, including every API call against the OpenAPI schema
```

### Mobile tests

The widget tests drive the real screens against an in-memory API that answers with
responses recorded from the demo data (`test/fixtures`):

```sh
cd apps/mobile
flutter test
```

After changing the API or the demo data, record the fixtures again against a local API
with fresh demo data, then update the screenshots in `docs/images/mobile`:

```sh
python3 tool/capture_fixtures.py http://localhost:8000
flutter test tool/screenshots --update-goldens
```

The web screenshots in `docs/images/web` come from the Docker stack with fresh demo data
(`docker compose up`, then `seed_demo`), taken by Playwright's own image so nothing needs
installing. Set `DEMO_PASSWORD` to the password `seed_demo` printed, then, from the
repository root:

```sh
docker run --rm --network host -e DEMO_PASSWORD -v "$PWD:/work" -w /work/tools/screenshots \
  mcr.microsoft.com/playwright:v1.66.0-noble \
  sh -c 'npm install --no-save playwright@1.66.0 && node web.mjs'
```

## Generated files

Some files are generated and checked in. CI fails when they are out of date.

| File | Regenerate with |
| --- | --- |
| `openapi/openapi.json` | `make api-openapi` |
| `apps/web/src/lib/api/schema.ts`, `examples/book-a-pro/src/schema.d.ts` | `make web-api-types` |
| `apps/mobile/lib/l10n/app_localizations*.dart` | `flutter gen-l10n` (any `flutter` build does it) |
| Database migrations | `uv run python manage.py makemigrations` |
| App icons, favicon, sharing picture | `cd apps/mobile && uv run --no-project --with cairosvg --with pillow python tool/make_icons.py` (from `brand/`) |

`make openapi` does the first two at once. Change the API, then run it and commit the
schema with the code.

## Changing the API

1. Change models, services and endpoints in `apps/api/maalem/<app>/`.
2. Add tests in `apps/api/tests/`.
3. `uv run python manage.py makemigrations` if models changed.
4. `make openapi`, then fix the web app and the mobile app where the types changed.
5. Keep the API backward compatible: the mobile app in users' hands calls the old
   endpoints until they update. Add fields and endpoints rather than renaming them.

## Adding a text

Every text exists in French (the reference), Arabic, English and Spanish. The web app's
dictionaries are `apps/web/src/lib/i18n/{fr,ar,en,es}.ts`; the type checker and a unit test
require the same keys in each. The mobile app's are `apps/mobile/lib/l10n/app_{fr,ar,en,es}.arb`.
The API stores the four versions of reference data (categories, cities, districts) and of
notification texts (`maalem/notifications/templates.py`), and answers in the language of
`Accept-Language`, falling back to French.

## Debugging

- API logs: the `runserver` console, or `docker compose logs -f api worker`.
- Interactive API docs: `http://localhost:8000/api/v1/docs`; sign in with
  `POST /auth/login` and use the access token with "Authorize".
- Back office: `http://localhost:5173/staff` with `admin@demo.maalem.ma`. The Django admin,
  `http://localhost:8000/admin/`, shows the raw data to the same account.
- The web app's server logs API errors in the `pnpm dev` console.
