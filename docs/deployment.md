# Deployment

Maalem ships as two Docker images, one for the API and one for the web app. The root
`docker-compose.yml` runs them with PostgreSQL, Redis and Caddy, and is a sound base for a
single server. For other platforms (Kubernetes, a PaaS), run the same processes listed below.

## Images

| Image | Built from | Processes |
| --- | --- | --- |
| `ghcr.io/usmhic/maalem-api` | `apps/api/Dockerfile` | `gunicorn` (default command), `python manage.py db_worker`, `python manage.py run_maintenance --every 300`, `python manage.py migrate` |
| `ghcr.io/usmhic/maalem-web` | `apps/web/Dockerfile` | `node build` (default command) |

The `Docker images` workflow publishes both to GitHub Container Registry: releases (`v*`
tags) for `linux/amd64` and `linux/arm64`, and every push to `main` for `linux/amd64`. Pull
requests publish nothing; CI builds and tests the images there.

| Tag | Example | Points to |
| --- | --- | --- |
| Version | `ghcr.io/usmhic/maalem-api:1.2.3` | That release, never moved |
| Minor | `ghcr.io/usmhic/maalem-api:1.2` | The latest patch of 1.2 |
| `latest` | `ghcr.io/usmhic/maalem-api:latest` | The latest release |
| `main` | `ghcr.io/usmhic/maalem-api:main` | The latest commit on `main`, not a release |
| Commit | `ghcr.io/usmhic/maalem-api:sha-1a2b3c4` | The commit the image was built from |

No version has been released yet. Until the first one, use `main` on a test server and
`sha-<commit>` on a real one: it never moves. Each run of the **Docker images** workflow on GitHub
lists the tags it published.

GitHub keeps new images private. To let any server download them, the owner of the repository opens
each image under **Packages** and sets **Package settings → Change visibility → Public**. Otherwise,
run `docker login ghcr.io` on the server first, or build the images there, as the steps below do.

Pin a version (or a minor) on servers rather than `latest`. Both images run as a non-root
user, have a `HEALTHCHECK`, carry the standard `org.opencontainers.image.*` labels (source,
license, version, revision), and take all their settings from the environment
([configuration.md](configuration.md)).

To build them yourself, from the repository root:

```sh
docker compose build                                   # maalem-api:local and maalem-web:local
docker build -t maalem-api:dev apps/api                # or one image on its own
```

Builds keep the Python and pnpm download caches between runs, and dependencies are installed
in their own layer, so changing only the code rebuilds in seconds. In CI the layers are cached
in GitHub Actions and shared by the CI and Docker images workflows.

## A server with Docker Compose

Needs: a Linux server with Docker and Compose v2, a domain name whose DNS points to it,
and ports 80 and 443 open.

1. Get the code and create the settings:

   ```sh
   git clone https://github.com/usmhic/maalem.git && cd maalem
   git checkout v1.2.3                     # a released version; skip this until there is one
   cp .env.example .env
   ```

2. Edit `.env`:

   ```sh
   DJANGO_SECRET_KEY=<openssl rand -hex 32>
   JWT_SECRET=<openssl rand -hex 32>
   POSTGRES_PASSWORD=<openssl rand -hex 32>
   DOMAIN=maalem.example.com
   PUBLIC_URL=https://maalem.example.com
   HTTP_PORT=80
   HTTPS_PORT=443
   DJANGO_ADMIN_URL=<a-hard-to-guess-path>/
   EMAIL_URL=smtp+tls://user:password@smtp.example.com:587
   DEFAULT_FROM_EMAIL=Maalem <no-reply@maalem.example.com>
   ```

   For real payments, add `MAALEM_ENV=production`, `PAYMENT_GATEWAYS=cmi`, and the CMI
   values (see [Payments](#payments-with-cmi)). Without them the stack runs as `staging`
   with the sandbox gateway, which is right for a test server and wrong for real customers.

3. Start it:

   ```sh
   docker compose up -d --build
   ```

   The `migrate` service applies migrations (and creates the launch data: six Moroccan
   cities and their districts, the service categories and a default fee policy) before the API starts.
   Caddy requests a TLS certificate for `DOMAIN` on its first start.

4. Create the administrator's account. It opens the back office (`/staff`) and the Django admin, and makes
   other accounts staff from **Accounts** ([running the platform](administration.md)):

   ```sh
   docker compose run --rm api python manage.py createsuperuser
   ```

Only load the demo data (`seed_demo`) on a test server: it creates accounts with a
published password.

### What runs

| Service | Role |
| --- | --- |
| `proxy` | Caddy: TLS, compression, security headers, routes requests (see `deploy/Caddyfile`), serves uploaded files from the `media` volume |
| `web` | SvelteKit server |
| `api` | Django API, admin and payment pages |
| `worker` | Background tasks: emails and notifications |
| `scheduler` | Every 5 minutes: expires unanswered or unpaid requests, releases earnings |
| `migrate` | One-shot: database migrations, before `api`, `worker` and `scheduler` start |
| `db` | PostgreSQL 19, data in the `postgres19` volume |
| `redis` | Cache and throttling |

### Health checks

- `GET /health/` returns `200 {"status": "ok", "database": "ok"}`, or `503` when the
  database is unreachable. Use it for uptime monitoring.
- `docker compose ps` shows the health of `db`, `redis`, `api` and `web`.
- Logs: `docker compose logs -f api worker`.

### Upgrades

```sh
git fetch --tags && git checkout v1.3.0    # or, until there is a release: git pull
docker compose up -d --build
```

Back up the database first, as [below](#backups), and check `/health/` afterwards.

`migrate` runs again before the new API starts. Read [CHANGELOG.md](../CHANGELOG.md)
before upgrading; changes that need action are listed under "Breaking".

### What a push to `main` publishes

| What | Workflow | When |
| --- | --- | --- |
| Project website | `pages.yml` | the documentation or `docs/site` changed |
| Docker images | `docker.yml` | every push; a version tag `vX.Y.Z` publishes a release's images |
| Mobile app, tested | `mobile-native.yml` | the app changed: built and walked through on both systems, not released |

Each can also be started by hand: **Actions**, the workflow, **Run workflow**. Nothing updates a
server by itself: that is the step above, when you choose.

### Upgrading PostgreSQL

A new major version of PostgreSQL can't read the previous one's data files, so each major
version gets its own volume (`postgres19` for PostgreSQL 19) and the data moves with a dump
and a restore. The old volume is left as it was, to go back to if anything goes wrong.

From PostgreSQL 17 (the `postgres` volume) to 19:

```sh
# 1. With the old version still running, dump the database.
docker compose exec -T db pg_dump -U maalem -Fc maalem > maalem-before-pg19.dump

# 2. Move to the new version: PostgreSQL 19 starts on a new, empty volume.
git pull
docker compose up -d --build

# 3. Restore the dump over the empty database, then restart the API and its workers.
docker compose exec -T db pg_restore -U maalem -d maalem --clean --if-exists < maalem-before-pg19.dump
docker compose restart api worker scheduler
```

Check the site, then remove the old volume when you no longer need it
(`docker volume ls` shows its name, usually `maalem_postgres`).

### Backups

The data to keep is the `postgres19` volume and, without S3, the `media` volume.

```sh
docker compose exec -T db pg_dump -U maalem -Fc maalem > maalem-$(date +%F).dump
docker run --rm -v maalem_media:/media:ro -v "$PWD:/backup" alpine tar czf /backup/media-$(date +%F).tgz -C /media .
```

Restore a database dump into an empty database:

```sh
docker compose exec -T db pg_restore -U maalem -d maalem --clean --if-exists < maalem-2026-12-17.dump
```

Keep copies off the server, and test a restore from time to time.

## Uploaded files on S3

Set `S3_BUCKET` and the other `S3_*` variables to store pictures in any S3-compatible
bucket. The bucket's files must be publicly readable, directly or through
`S3_PUBLIC_DOMAIN`. The `media` volume is then unused.

## Payments with CMI

1. Get a merchant account from CMI and its credentials: client ID and store key.
2. Set `PAYMENT_GATEWAYS=cmi`, `CMI_CLIENT_ID`, `CMI_STORE_KEY`, and `CMI_GATEWAY_URL` to the
   production URL CMI gives you (the default is CMI's test gateway).
3. Make sure `PUBLIC_URL` (or `PUBLIC_API_URL`) is the public HTTPS address: each payment
   sends CMI the callback URL `https://<your domain>/pay/callback/cmi/`, and a booking is
   only confirmed when this signed callback arrives.

Test against CMI's test gateway on a staging server before switching to production.

## Mobile apps

Build the Android and iOS apps with the production API:

```sh
cd apps/mobile
flutter build appbundle --release --dart-define=API_URL=https://maalem.example.com --dart-define=WEB_URL=https://maalem.example.com
flutter build ipa --release --dart-define=API_URL=https://maalem.example.com --dart-define=WEB_URL=https://maalem.example.com
```

The phones need an address with a valid certificate: set `DOMAIN` in the server's `.env` and Caddy gets one
by itself (see above). The apps refuse to start with a plain `http` address. Check it from a phone, away from
your own Wi-Fi, by opening `https://<your domain>/health/`.

Signing and store publication are described in [apps/mobile/README.md](../apps/mobile/README.md).

## Checklist before going live

- Real secrets in `.env`, which stays on the server and out of Git.
- `MAALEM_ENV=production`, `PAYMENT_GATEWAYS=cmi`, CMI callback URL registered.
- A hard-to-guess `DJANGO_ADMIN_URL`, and a staff account with a strong password.
- A working `EMAIL_URL` (sign-up, booking and payment emails).
- Backups scheduled, and a restore tested.
- Uptime monitoring on `/health/`.
