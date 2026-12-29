# 1. Run it

[Tutorial index](README.md) · Next: [2. Follow a booking](02-follow-a-booking.md)

## Start the city

From the repository root, start the whole stack with the `mail` profile, which adds a
mailbox that catches every email Maalem sends:

```sh
echo "EMAIL_URL=smtp://mailpit:1025" >> .env
docker compose --profile mail up -d --build
docker compose run --rm api python manage.py seed_demo
```

Open <http://localhost:8080> (the site) and <http://localhost:8025> (the mailbox, empty for
now). The demo created an administrator, a staff member, customers and professionals spread over
six cities, from Casablanca to Agadir, all with the password `maalem-demo`.

Keep these two helpers in your terminal for the rest of the tutorial:

```sh
API=http://localhost:8080/api/v1
login() {
  curl -s $API/auth/login -H 'Content-Type: application/json' \
    -d "{\"email\": \"$1\", \"password\": \"maalem-demo\"}" | jq -r .access_token
}
```

**Under the hood.** Eight containers are running: PostgreSQL, Redis, the API, its worker,
its scheduler, the web app, Mailpit, and Caddy in front of them all (a ninth, `migrate`,
set up the database and stopped). Only Caddy and Mailpit's page are published on a port.
[docker-compose.yml](../../docker-compose.yml) is short and commented; read it now, it is the
map of everything that follows.

## Look around

Before any code, click around as a customer would:

- On <http://localhost:8080>, pick a city, search for a plumber, open **Youssef Plomberie**
  in Tangier and look at the services, reviews and free slots.
- Sign in as `amina@demo.maalem.ma` (password `maalem-demo`) and open **Réservations**: the
  demo created bookings in several states for this account.
- Sign out and in again as `youssef.plombier@demo.maalem.ma`, then as `admin@demo.maalem.ma`: a
  professional and the team each land in their own workspace.
- Open the language menu (the globe) and pick العربية: the whole page turns right to left.
  English and Spanish are there too.
- Open <http://localhost:8080/api/v1/docs>: every endpoint of the API, with a "Try it out"
  button.

✅ **Checkpoint.** You should see six cities and the recommended professionals on the home
page, Amina's bookings
once signed in, and an empty mailbox on <http://localhost:8025>.

🧩 **Which container answers when you open <http://localhost:8080/pros>, and which one
answers <http://localhost:8080/api/v1/providers>?**

<details><summary>Answer</summary>

Caddy receives both. It sends `/api/*` (and `/pay/*`, `/health/`, the admin) to the `api`
container, and everything else to the `web` container, whose SvelteKit server then calls
the API itself. See [deploy/Caddyfile](../../deploy/Caddyfile).

</details>
