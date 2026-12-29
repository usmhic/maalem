# Scaling and hosting

How Maalem grows from one small server to a setup that can serve every city in Morocco,
and later other countries, where each part should run, and what it costs. The short version: **keep the modular
monolith, keep PostgreSQL as the single source of truth, and add machines before adding
technologies.**

- [The shape of the system](#the-shape-of-the-system)
- [Stage 1: one server](#stage-1-one-server)
- [Stage 2: split state from compute](#stage-2-split-state-from-compute)
- [Stage 3: several cities](#stage-3-several-cities)
- [Beyond Morocco](#beyond-morocco)
- [Where each service runs](#where-each-service-runs)
- [Personal data and where it lives](#personal-data-and-where-it-lives)
- [Supporting services considered](#supporting-services-considered)
- [Optional services in this repository](#optional-services-in-this-repository)

## The shape of the system

```mermaid
flowchart LR
    browser([Browser]) --> proxy
    phone([Android / iOS app]) --> proxy
    proxy[Reverse proxy<br/>Caddy or load balancer]
    proxy -->|pages| web[Web app<br/>SvelteKit]
    proxy -->|/api /pay /admin| api[API<br/>Django + Gunicorn]
    web -->|/api/v1 with the user's token| api
    api --> db[(PostgreSQL<br/>data + task queue)]
    api --> cache[(Redis<br/>cache, throttling)]
    api --> files[(Object storage<br/>pictures)]
    worker[Worker<br/>db_worker] --> db
    scheduler[Scheduler<br/>run_maintenance] --> db
    worker --> mail[Email provider]
    worker --> push[Push service]
    api <--> cmi[CMI payment gateway]
```

What makes it scale is already in the code:

- **The web app, the API and the worker keep no state of their own.** Sessions are cookies
  and JWTs, so any copy of a process can answer any request. Adding capacity means running
  more copies.
- **PostgreSQL holds all state**, including the background task queue
  ([django-tasks-db](https://github.com/RealOrangeOne/django-tasks)). One system to back up,
  monitor and reason about.
- **Uploads can live outside the server** in any S3-compatible bucket (`S3_BUCKET`), which
  is what lets the API run on more than one machine.
- **The scheduler is safe to run twice.** `run_maintenance` locks each booking and earning it
  touches and checks its state again, so an accidental second copy does no harm. One copy is
  enough.

A marketplace for local services is a small workload by web standards. Even 10,000 bookings
a day in one city is about one write every few seconds; people browsing are what creates
load, and that is cheap reads behind a cache. A single modern server handles the first years.

## Stage 1: one server

**For:** launch across Morocco's main cities, up to a few thousand bookings a day.

```mermaid
flowchart TB
    subgraph server [One server: docker compose]
        caddy[Caddy + TLS] --> web & api
        api & worker & scheduler --> pg[(PostgreSQL)] & redis[(Redis)]
        api --> media[(media volume)]
    end
    backups[(Off-site backups<br/>object storage)]
    pg -. daily pg_dump .-> backups
```

This is exactly `docker-compose.yml`, as [deployment.md](deployment.md) explains. Add:

- the `backup` profile (below) and a copy of its dumps off the server, for example with
  `rclone` to an object storage bucket;
- an email provider through `EMAIL_URL`;
- error tracking through `SENTRY_DSN`;
- an external uptime check on `/health/`.

**Where:** a VPS in a data centre close to Morocco (Paris, Madrid, Marseille, Frankfurt) or
in Morocco itself (see [personal data](#personal-data-and-where-it-lives)). 4 vCPU and 8 GB
of memory is comfortable.

**Cost (estimate):** roughly €10 to €30 a month: a 4 vCPU / 8 GB server from a provider such as
Hetzner, OVHcloud or Scaleway, plus a small object storage bucket for off-site backups.
Check the providers' current prices; Hetzner's, for example, rose twice in 2026
([price list](https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/)).

**Move on when** the server stays above about 60% CPU at peak, a restart or upgrade means
downtime you can no longer accept, or the database needs more memory than the apps leave it.

## Stage 2: split state from compute

**For:** several thousand bookings a day, or when downtime starts to cost real money.

```mermaid
flowchart TB
    lb[Load balancer + TLS]
    subgraph apps [2 or more app servers, identical]
        web1[web] & api1[api]
        web2[web] & api2[api]
    end
    lb --> web1 & web2
    lb --> api1 & api2
    w[worker server<br/>db_worker x N + one scheduler]
    pg[(Managed PostgreSQL<br/>with a standby)]
    redis[(Redis)]
    s3[(Object storage + CDN<br/>pictures)]
    api1 & api2 & w --> pg & redis
    api1 & api2 --> s3
```

Changes, all configuration, no code:

| Change | How | Why |
| --- | --- | --- |
| Managed PostgreSQL with a standby | `DATABASE_URL` | Automatic failover, point-in-time recovery and upgrades handled for you. |
| Uploads in object storage | `S3_BUCKET`, `S3_ENDPOINT_URL`, `S3_PUBLIC_DOMAIN` | Several API servers must see the same pictures; a CDN serves them close to users. |
| Two or more app servers | the same images, behind a load balancer | One server can fail or be upgraded without downtime. |
| Redis shared by every API server | `REDIS_URL` | Throttling must count requests across servers. |
| Workers on their own server | more `db_worker` processes | Emails and pushes never slow down requests. |

Keep a single scheduler. Run database migrations once per release (the `migrate` service),
before the new app version starts.

**Cost (estimate):** roughly €100 to €300 a month, most of it the managed PostgreSQL with a
standby (for example [UpCloud's plans](https://upcloud.com/docs/products/managed-postgresql/pricing/)),
plus two or three small app servers, a load balancer and object storage with a CDN. Check
current prices before budgeting.

**Move on when** a single PostgreSQL primary is the bottleneck, or you open other cities
far apart.

## Stage 3: several cities

**For:** Maalem in many Moroccan cities, tens of thousands of bookings a day.

**Cost (estimate):** from several hundred euros a month, growing with traffic: mostly the
database (primary, standby and replica) and the number of app servers.

- **Read replica** for searches and listings, with the primary kept for writes. Django
  supports this with a database router.
- **PgBouncer** in front of PostgreSQL, so dozens of app processes share a small pool of
  connections.
- **Autoscaled app servers**, on a container platform (Kubernetes, Nomad, or a managed
  container service). The images, health checks and environment variables are already
  built for this.
- **Real push notifications**: replace the logging backend (the `PUSH_BACKEND` setting) with Firebase
  Cloud Messaging for Android and APNs for iOS.
- **Search** stays in PostgreSQL (indexes on city, category and district); add trigram
  indexes for fuzzy text before reaching for a search engine.

Cities are rows in the `geo` app, not separate deployments: one platform serves them all.
The launch data has Casablanca, Rabat, Marrakech, Tangier, Fès and Agadir with their main
districts; adding a city is a migration or a few clicks in the back office
([architecture.md](architecture.md#cities-and-countries)).

## Beyond Morocco

Maalem is built so that a second country is mostly configuration and data, not a rewrite.

**Already in place**

- Every city records its country (ISO code) and its own time zone, and availability is
  computed in the professional's city time zone.
- The interface speaks French, Arabic, English and Spanish, picks the browser's or phone's
  language, and the API answers in the language of `Accept-Language`.
- Payment gateways are pluggable (`PAYMENT_GATEWAYS`), and fees come from rules edited in
  the back office.
- Cities and the default city are data and settings (`DEFAULT_CITY`), never code.

**Still Moroccan today**, and what to change when a first city abroad is planned:

| Part | Today | For another country |
| --- | --- | --- |
| Currency | One platform currency, MAD (`CURRENCY`) | Run one deployment per country (simplest), or move the currency onto the country and keep amounts per currency |
| Card payments | CMI, used by Moroccan banks | Add a gateway for that country behind the same interface (for example Stripe or Adyen in Europe) |
| Payouts | 24-digit Moroccan RIB | A bank account check per country (IBAN in Europe) |
| Phone numbers | Moroccan format in examples and demo data | Store E.164 numbers (already the case) and validate per country |
| Personal data | Hosting chosen for Moroccan law 09-08 | Check the destination's rules before moving data; a deployment per country keeps each country's data where its law expects |

**Recommendation:** grow city by city inside Morocco on one platform; open the first
country abroad as its own deployment of the same code, with its own database, currency and
gateway. That keeps money and personal data separate by law and needs no change to the
data model. Move to one multi-country platform only when people need one account across
countries.

## Where each service runs

| Service | Start (stage 1) | Later (stages 2 and 3) | Examples | Why |
| --- | --- | --- | --- | --- |
| Reverse proxy, TLS | Caddy in Compose | Provider load balancer, or Caddy on each app server | Hetzner, Scaleway or OVHcloud load balancers | Automatic certificates; one public entry point. |
| Web app (SvelteKit) | Compose | 2+ app servers or containers | Any VPS; Scaleway or OVHcloud containers | Stateless; scales by copies. |
| API (Django) | Compose | 2+ app servers or containers | Any VPS; Scaleway or OVHcloud containers | Stateless; scales by copies. |
| Worker (`db_worker`) | Compose | Its own server, several processes | Same as the API | Keeps slow work (email, push) off requests. |
| Scheduler (`run_maintenance`) | Compose | One process, next to the workers | Same as the API | Periodic jobs; one copy is enough. |
| PostgreSQL | Compose, with daily dumps | Managed service with a standby, then a read replica | Scaleway, OVHcloud, UpCloud managed PostgreSQL | The only stateful service: worth paying someone to run it. |
| Redis | Compose | Managed or self-hosted, one small instance | Scaleway or OVHcloud managed Redis, or Valkey on an app server | Cache and throttling; losing it loses nothing important. |
| Pictures | `media` volume | S3-compatible object storage + CDN | Hetzner, Scaleway or OVHcloud object storage; Bunny or Cloudflare CDN | Shared by every API server; served near users. |
| Email | Console in development, then an SMTP provider (`EMAIL_URL`) | Same | Brevo, Postmark, Amazon SES | Deliverability (SPF, DKIM) is a provider's job. |
| Push notifications | Logged only | FCM and APNs | Firebase Cloud Messaging, Apple Push Notification service | Needed once the mobile apps are in the stores. |
| Payments | CMI (sandbox before) | Same | CMI | The gateway of Moroccan banks. |
| Errors | `SENTRY_DSN` (Sentry or self-hosted GlitchTip) | Same, with tracing | Sentry, GlitchTip | Know about errors before users report them. |
| Uptime | External check on `/health/` | Same | Uptime Kuma (self-hosted), Better Stack | Alerts when the site is down. |
| Backups | `backup` profile + off-site copy | Provider's point-in-time recovery + off-site dumps | Any object storage in another data centre | A backup you have restored once is the only backup you can trust. |
| Container images | GitHub Container Registry | Same | GitHub Container Registry | Built and published by CI. |

## Personal data and where it lives

Maalem stores personal data of Moroccan users: names, phone numbers, addresses, messages.
Morocco's law 09-08 governs it, and the national commission (CNDP) requires prior
authorisation before personal data is transferred to another country, which includes
hosting it abroad ([DLA Piper's summary](https://www.dlapiperdataprotection.com/?c=MA&t=law)).
Before going live, either host the database and files in Morocco, or obtain the CNDP's
authorisation for hosting in another country. If Maalem ever serves people in the European
Union, the GDPR applies to them as well. Ask a lawyer: this page is not legal advice.

Whatever the location, the database and the backups hold everything personal; pictures and
logs hold less. Encrypt backups and keep them in the same jurisdiction as the database.

## Supporting services considered

Each technology is added only when it removes a real limit. **Added** means it is in the
repository today, **Later** that it has a clear trigger, **Not needed** that Maalem's
workload does not call for it.

| Service | Decision | Why | Trigger to revisit |
| --- | --- | --- | --- |
| PostgreSQL | Added | All state, including the task queue: one system to run and back up. | |
| Redis | Added | Cache and request throttling shared by every API process. Optional in development. | |
| Object storage (S3) | Added, opt-in | `S3_BUCKET` moves pictures off the server, which is what lets the API run on several machines. | Stage 2. |
| Email catcher (Mailpit) | Added, `mail` profile | See every email the platform sends in development and staging, without sending any. | |
| Database backups | Added, `backup` profile | Daily dumps on a single server, the minimum before real users. | Replace with the provider's point-in-time recovery at stage 2. |
| Error tracking (Sentry, GlitchTip) | Added, opt-in | `SENTRY_DSN` reports API errors before users do. | |
| CDN | Later | Pictures are small and few at launch. | Many pictures, or users far from the server. |
| Push (FCM, APNs) | Later | Notifications are logged until the apps are in the stores. | Mobile apps published. |
| Read replica, PgBouncer | Later | One PostgreSQL handles stage 1 and 2 easily. | The primary becomes the bottleneck (stage 3). |
| Prometheus, Grafana, OpenTelemetry | Later | Error tracking and an uptime check cover what a small team needs first. | Several servers and someone on call. |
| Kubernetes | Later | A Compose file on one server is easier to run, debug and pay for; the images are ready. | Stage 3. |
| RabbitMQ, Kafka or another broker | Not needed | Background jobs are emails and pushes, a few per booking. The PostgreSQL queue handles far more than that, is backed up with the data, and needs nothing new to run. | Millions of jobs a day, or other systems consuming Maalem's events. Even then, Redis-backed tasks come first. |
| Elasticsearch, Meilisearch | Not needed | Search filters by city, category, district, price and rating, which PostgreSQL indexes do well. | Fuzzy multilingual text search over a very large catalogue. |
| Microservices | Not needed | One team, one domain, one database. Splitting would add network calls and deployments without adding capacity. | Separate teams owning separate parts. |
| Local S3 server in Compose | Not needed | The `media` volume works on one server, and production should use managed object storage. `minio/minio` is no longer published; [SeaweedFS](https://github.com/seaweedfs/seaweedfs) (`chrislusf/seaweedfs`) or [Garage](https://garagehq.deuxfleurs.fr/) are good self-hosted choices. | Self-hosting on several servers without a provider's object storage. |

## Optional services in this repository

The default `docker compose up` is unchanged. These start only when you ask for their
profile:

| Profile | Service | Use it for |
| --- | --- | --- |
| `mail` | [Mailpit](https://mailpit.axllent.org/) on <http://localhost:8025> | Read every email the platform sends, without sending any. Set `EMAIL_URL=smtp://mailpit:1025` in `.env`. |
| `backup` | `pg_dump` once a day into the `backups` volume, one file per weekday (the last seven days) | A first line of backups on a single server. Copy them off the server too. |

```sh
docker compose --profile mail --profile backup up -d
```

Error tracking needs no extra container: set `SENTRY_DSN` and the API reports errors to
Sentry or to a self-hosted [GlitchTip](https://glitchtip.com/), which speaks the same
protocol.
