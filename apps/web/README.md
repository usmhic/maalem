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

| Space        | Folder                     | Routes                                                                                                                                                                                               |
| ------------ | -------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Public       | `routes/(site)`            | `/`, `/pros` (search), `/pros/[slug]`, `/pros/[slug]/book`, `/login`, `/register`, `/forgot-password`, `/reset-password`                                                                             |
| Customer     | `routes/(site)`            | `/bookings`, `/bookings/[ref]`, `/messages`, `/messages/[id]`, `/notifications`, `/account`, `/disputes/[id]`, `/pro/onboarding`                                                                     |
| Professional | `routes/(workspace)/pro`   | `/pro`, `/pro/bookings`, `/pro/bookings/[ref]`, `/pro/messages`, `/pro/services`, `/pro/availability`, `/pro/profile`, `/pro/earnings`, `/pro/reviews`, `/pro/notifications`, `/pro/disputes/[id]`   |
| Staff        | `routes/(workspace)/staff` | `/staff`, `/staff/professionals`, `/staff/people`, `/staff/bookings`, `/staff/disputes`, `/staff/payments`, `/staff/reviews`, `/staff/cities`, `/staff/categories`, `/staff/fees`, `/staff/activity` |

The site has a header and a footer (`SiteFrame`); the workspaces share a sidebar and their building
blocks in `lib/components/workspace/`. Pages that customers and professionals both have (a booking, a
dispute, messages, notifications) are written once in `lib/views/`, with their server part in
`lib/server/views/`: the route only says for which space it is, and sends the other side to its own page.
