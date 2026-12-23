# Example: book a professional through the API

A short Node script that does what the apps do when a customer books: sign in,
search for a plumber, read their services and free slots, get a price estimate
and send the booking request. It uses [openapi-fetch](https://openapi-ts.dev/openapi-fetch/)
with types generated from [`openapi/openapi.json`](../../openapi/openapi.json),
so every path, parameter and response field is checked by TypeScript.

## Run

You need Node 26 or newer, pnpm, and a Maalem API with the demo data. With
Docker, from the repository root:

```sh
docker compose up -d --build
docker compose run --rm api python manage.py seed_demo
```

Then, in this folder:

```sh
pnpm install
pnpm start
```

```
Signed in as Omar Client.
Found 1 plumber(s); picking Youssef Plomberie.
Service: Réparation de fuite, 250.00 MAD.
Estimate: 250.00 MAD + 12.50 MAD fee = 262.50 MAD.
Booked MLM-MWCY3J for 18/12/2026 10:30:00: pending.
```

Each run creates a new pending request for the demo plumber; sign in to the web
app as `youssef.plombier@demo.maalem.ma` (password `maalem-demo`) to accept it.
The names and data are fictional.

| Variable          | Default                 |
| ----------------- | ----------------------- |
| `MAALEM_API_URL`  | `http://localhost:8080` |
| `MAALEM_EMAIL`    | `omar@demo.maalem.ma`   |
| `MAALEM_PASSWORD` | `maalem-demo`           |

For a local API started with `manage.py runserver`, use `MAALEM_API_URL=http://localhost:8000`.

## Checks

```sh
pnpm typecheck   # TypeScript against the API's types
pnpm api:types   # regenerate src/schema.d.ts after the API changes
```
