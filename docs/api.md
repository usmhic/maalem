# API

The API lives under `/api/v1`. Its OpenAPI 3 schema is checked in as
[`openapi/openapi.json`](../openapi/openapi.json), and a running API serves interactive
documentation at `/api/v1/docs`. The web app, the mobile app and
[examples/book-a-pro](../examples/book-a-pro) all use it.

## Areas

| Tag | Paths | For |
| --- | --- | --- |
| auth | `/auth/register`, `/auth/login`, `/auth/refresh`, `/auth/logout`, `/auth/password/forgot`, `/auth/password/reset` | Everyone |
| account | `/me` | Signed-in users |
| reference data | `/categories`, `/cities`, `/cities/{slug}/districts`, `/config` | Everyone |
| professionals | `/providers`, `/providers/{slug}`, `/providers/{slug}/availability` | Everyone |
| bookings | `/bookings`, `/bookings/estimate`, `/bookings/{reference}/…` | Customers and professionals |
| payments | `/payments`, `/bookings/{reference}/pay` | Customers |
| messages | `/conversations/…` | Customers and professionals |
| notifications | `/notifications/…` | Signed-in users |
| reviews | `/bookings/{reference}/review`, `/me/reviews`, `/pro/reviews/…` | Customers and professionals |
| disputes | `/bookings/{reference}/dispute`, `/disputes/…` | Customers, professionals, staff |
| professional dashboard | `/pro/…` | Professionals |
| back office | `/staff/…` | Staff |

## Authentication

```http
POST /api/v1/auth/login
Content-Type: application/json

{"email": "<email>", "password": "<password>"}
```

```json
{
  "access_token": "eyJ…",
  "refresh_token": "…",
  "token_type": "Bearer",
  "expires_in": 900,
  "user": {"id": 2, "email": "<email>", "…": "…"}
}
```

- Send the access token on every call: `Authorization: Bearer <access_token>`.
- Access tokens last 15 minutes (`JWT_ACCESS_TTL_MINUTES`). When a call returns `401`,
  get a new pair with `POST /auth/refresh {"refresh_token": "…"}`.
- Refresh tokens rotate: each refresh returns a new one and the old one stops working.
  Keep only the latest. `POST /auth/logout` revokes it.
- Store tokens in the platform's secure storage. Browsers should not hold them in
  JavaScript; the web app keeps them in `httpOnly` cookies on its own server.

### Forgotten passwords

`POST /auth/password/forgot {"email": "…"}` emails a link to `PUBLIC_WEB_URL/reset-password?token=…`
in the user's language. It answers `{"ok": true}` whether or not the address has an account.
`POST /auth/password/reset {"token": "…", "new_password": "…"}` sets the new password and signs out
every device. A link works once, for an hour; after that the call fails with `invalid_reset_token`,
and with `weak_password` when the password is too easy to guess.

## Requests and responses

- **Language**: send `Accept-Language: fr` or `ar`. Names, descriptions and notifications
  follow it. French is the default.
- **Money**: every amount is an integer number of centimes of Moroccan dirham (MAD):
  `25000` is 250.00 MAD. Show it with two decimals and never use floating point.
- **Dates and times**: ISO 8601 with a time zone offset. Show them in `Africa/Casablanca`.
- **Lists** are paginated with `page` and `page_size` and return `{"items": [...], "count": n}`.
- **References**: bookings and payments are identified by a short reference such as
  `MLM-8GHDYF`, which customers and professionals can read to each other.

## Errors

Every error has the same shape:

```json
{"code": "slot_unavailable", "detail": "This time slot is no longer available.", "errors": []}
```

Switch on `code`, which is stable, and show your own translated message; `detail` is an
English explanation for developers. Validation errors use `code: "validation_error"` and
list the fields in `errors`. Common status codes: `400` invalid request, `401` not signed
in, `403` not allowed, `404` not found, `409` not allowed in the booking's current state,
`429` too many requests.

## Booking a professional

The flow that [examples/book-a-pro](../examples/book-a-pro/src/main.ts) runs:

1. `GET /providers?category=plomberie&sort=rating` to find professionals.
2. `GET /providers/{slug}` for their services, and `GET /providers/{slug}/availability`
   for free slots.
3. `POST /bookings/estimate` with the service, slot and address, to show the price with fees.
4. `POST /bookings` with the same body. The booking is `pending` until the professional answers.
5. Once it is `awaiting_payment`, `POST /bookings/{reference}/pay` returns a `checkout_url`
   to open in a browser. The booking becomes `confirmed` when the payment gateway confirms
   the payment; poll `GET /bookings/{reference}` or wait for the notification.

## Generating a client

Any OpenAPI generator works with `openapi/openapi.json`. For TypeScript, the web app and the
example use [openapi-typescript](https://openapi-ts.dev/) and openapi-fetch:

```sh
npx openapi-typescript openapi/openapi.json -o schema.d.ts
```

## Compatibility

The API is versioned in its path. Within `/api/v1`, changes are additive: new endpoints
and new optional fields. Removing or renaming a field, or changing its meaning, waits for
a new version, because installed mobile apps keep calling the old one.
