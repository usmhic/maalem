# Maalem web

Responsive, mobile-first web app for customers, professionals and staff, built with SvelteKit (Svelte 5) and served by `@sveltejs/adapter-node`.

## How it talks to the API

The browser never calls the API directly. SvelteKit's server acts as a backend-for-frontend:

- Access and refresh tokens are kept in `httpOnly`, `SameSite=Lax` cookies (`maalem_at`, `maalem_rt`).
- `src/lib/server/api.ts` creates a typed [openapi-fetch](https://openapi-ts.dev/openapi-fetch/) client per request. It adds the bearer token, the `Accept-Language` header, and refreshes expired tokens transparently.
- Types in `src/lib/api/schema.ts` are generated from `openapi/openapi.json` (`pnpm api:types`). CI fails if they drift from the API.
- Pages use form actions, so they keep working without JavaScript (progressive enhancement with `use:enhance`).

## Languages

French (default) and Arabic. Dictionaries live in `src/lib/i18n/{fr,ar}.ts`, and the Arabic one must have the same keys as the French one (the type checker enforces it). The language comes from the `lang` cookie, then from `Accept-Language`. In Arabic the page renders `dir="rtl"`, and the styles use logical CSS properties, so layouts mirror automatically.

## Commands

```sh
pnpm install
cp .env.example .env     # API_URL of a running API (see apps/api)
pnpm dev                 # http://localhost:5173
pnpm check               # svelte-check (types)
pnpm lint                # prettier + eslint
pnpm test                # vitest
pnpm build && node build # production server on :3000
pnpm api:types           # regenerate API types after changing the API
```

## Routes

| Area         | Routes                                                                                                                            |
| ------------ | --------------------------------------------------------------------------------------------------------------------------------- |
| Public       | `/`, `/pros` (search), `/pros/[slug]`, `/pros/[slug]/book`, `/login`, `/register`                                                 |
| Customer     | `/bookings`, `/bookings/[ref]`, `/messages`, `/messages/[id]`, `/notifications`, `/account`, `/disputes/[id]`                     |
| Professional | `/pro/onboarding`, `/pro`, `/pro/bookings`, `/pro/services`, `/pro/availability`, `/pro/profile`, `/pro/earnings`, `/pro/reviews` |
| Staff        | `/staff`                                                                                                                          |

A booking has one detail page, `/bookings/[ref]`. It shows the customer's or the professional's actions depending on who is viewing it.
