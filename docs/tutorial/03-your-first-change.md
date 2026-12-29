# 3. Your first change

[Tutorial index](README.md) · Previous: [2. Follow a booking](02-follow-a-booking.md) · Next: [4. Where next](04-where-next.md)

In chapter 2, Amina booked Youssef without knowing how long the answer could take. Let's
say so: the price estimate will say "the professional answers within 24 h", in all four
languages. It is a small feature, but it goes through every layer a real change touches:

```mermaid
flowchart LR
    test[1. A failing test] --> schema[2. API schema] --> view[3. API view]
    view --> openapi[4. OpenAPI and types] --> ui[5. Web page and translations] --> checks[6. Checks]
```

Set up the [development environment](../development.md) first (`make install`, and a
PostgreSQL for the tests), and create a branch:

```sh
git switch -c feat/estimate-response-time
```

## 1. Write the test first

Open [apps/api/tests/test_booking_flow.py](../../apps/api/tests/test_booking_flow.py). The first
test, `test_full_service_booking_lifecycle`, already checks the estimate's fees. Add one line
after that check:

```python
    estimate = ok(client.post("/bookings/estimate", booking_payload(provider)))
    assert estimate["fees"] == {
        ...
    }
    assert estimate["respond_within_hours"] == 24
```

Run it and watch it fail:

```sh
cd apps/api
MAALEM_ENV=test uv run pytest tests/test_booking_flow.py -k full_service
```

✅ **Checkpoint.** `KeyError: 'respond_within_hours'`. Good: the test knows what we want
before the code does.

## 2. Add the field to the schema

Response shapes live in each app's `schemas.py`. In
[apps/api/maalem/bookings/schemas.py](../../apps/api/maalem/bookings/schemas.py), add the field
to `EstimateOut`:

```python
class EstimateOut(Schema):
    title: str
    duration_minutes: int
    scheduled_end: datetime
    on_quote: bool
    fees: FeesOut
    respond_within_hours: int
```

Run the test again. It fails differently: `Field required ... respond_within_hours`. The
schema now promises a field that the view does not send, and Django Ninja refuses to break
that promise.

## 3. Fill it in the view

In [apps/api/maalem/bookings/api.py](../../apps/api/maalem/bookings/api.py), find the
`estimate` view (search for `def estimate`) and add the value to what it returns. The limit
is a setting, `BOOKING_RESPONSE_HOURS`, so read it rather than writing `24`:

```python
    return {
        "title": priced.title,
        "duration_minutes": priced.duration_minutes,
        "scheduled_end": payload.scheduled_start + timedelta(minutes=priced.duration_minutes),
        "on_quote": priced.base_amount is None,
        "fees": _fees_dict(fees),
        "respond_within_hours": settings.BOOKING_RESPONSE_HOURS,
    }
```

Careful: `_quote_dict` higher up in the file also returns `"fees": _fees_dict(fees)`. The
change belongs in `estimate` only.

```sh
MAALEM_ENV=test uv run pytest tests/test_booking_flow.py
```

✅ **Checkpoint.** All tests in the file pass.

🧩 **Why does the view hold no business rule here, when chapter 2 said rules live in
`services.py`?**

<details><summary>Answer</summary>

There is no rule to apply: the view only reports a setting. Deciding whether a booking has
expired, which uses that setting, does belong in a service (`expire_stale_bookings()` in
`bookings/services.py`), so that the API, the admin and the scheduler all apply it the same
way.

</details>

## 4. Regenerate the schema and the clients' types

The web app and the example client never guess what the API returns: their TypeScript
types are generated from `openapi/openapi.json`. From the repository root:

```sh
make openapi
git diff --stat
```

✅ **Checkpoint.** Three generated files changed: `openapi/openapi.json`,
`apps/web/src/lib/api/schema.ts` and `examples/book-a-pro/src/schema.d.ts`. CI fails if you
forget this step, so the clients and the API never drift apart.

## 5. Show it on the booking page

Every text exists in French, Arabic, English and Spanish. Add a line to the `book` section
of all four dictionaries, next to `freeCancellation`:

```ts
// apps/web/src/lib/i18n/fr.ts
		respondWithin: 'Le professionnel vous répond sous {h} h.',

// apps/web/src/lib/i18n/ar.ts
		respondWithin: 'يرد عليك المهني خلال {h} ساعة.',

// apps/web/src/lib/i18n/en.ts
		respondWithin: 'The professional answers within {h} h.',

// apps/web/src/lib/i18n/es.ts
		respondWithin: 'El profesional te responde en un plazo de {h} h.',
```

Then show it in the summary of
[apps/web/src/routes/(site)/pros/[slug]/book/+page.svelte](../../apps/web/src/routes/(site)/pros/%5Bslug%5D/book/+page.svelte),
just before the `book.payLater` line:

```svelte
		{#if data.estimate}<p class="small muted">
				{t('book.respondWithin', { h: data.estimate.respond_within_hours })}
			</p>{/if}
		<p class="small muted">{t('book.payLater')}</p>
```

Your editor already knows `respond_within_hours` is a number, thanks to step 4. Try typing
`data.estimate.respond_` and see it complete.

🧩 **What happens if you add the key to `fr.ts` and forget `es.ts`?**

<details><summary>Answer</summary>

`make typecheck` fails: every dictionary must have the same keys as the French one, so a
missing translation is caught before review, not by a Spanish-speaking user.

</details>

## 6. Run the checks and look at it

```sh
make lint typecheck test
cd apps/web && pnpm dev
```

Open a professional's booking page on <http://localhost:5173>, pick a slot, and read the
summary. Pick العربية in the language menu. ✅ Your sentence is there, right to left, and
in English and Spanish too.

You have touched a test, a schema, a view, generated types, four dictionaries and a page:
the same path as most features in Maalem.

## Extra credit

- **Mobile.** Show the same sentence in the Flutter app's booking screen: add the field to
  the estimate model in `apps/mobile/lib/api/models.dart`, the texts to
  the four `apps/mobile/lib/l10n/app_*.arb` files, and a widget test.
- **Changelog.** Add a line under "Unreleased" in [CHANGELOG.md](../../CHANGELOG.md).
- **Ship it.** Commit with a [Conventional Commit](https://www.conventionalcommits.org/)
  message (`feat: show how soon professionals answer in the estimate`), push, and open a
  pull request into `main`. That is exactly how real changes land; see
  [CONTRIBUTING.md](../../CONTRIBUTING.md).

Next: [4. Where next](04-where-next.md).
