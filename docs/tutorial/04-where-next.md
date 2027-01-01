# 4. Where next

[Tutorial index](README.md) · Previous: [3. Your first change](03-your-first-change.md)

You have run Maalem, followed a booking through every layer and changed it. Some ways to
keep going:

## Pick a first contribution

- Issues labelled **good first issue** on GitHub are small and explained.
- Translations: Arabic, English and Spanish texts live next to the French ones
  (`apps/web/src/lib/i18n/`, `apps/mobile/lib/l10n/`), and native speakers' corrections are
  always welcome.
- Open a city: add one with its districts, in a migration like
  `apps/api/maalem/geo/migrations/0006_morocco_cities.py`, and see it appear on the home
  page ([how cities work](../architecture.md#cities-and-countries)).
- The [challenges at the end of chapter 2](02-follow-a-booking.md#challenges) each point at
  code worth a test or a clearer error message.
- Found something confusing in this tutorial? Fixing it is a great first pull request.

Read [CONTRIBUTING.md](../../CONTRIBUTING.md) before you open one. Working with an AI
coding agent? Point it at [AGENTS.md](../../AGENTS.md), and still review and test what it
writes.

## Find your way around

| To understand | Read |
| --- | --- |
| The components and the decisions behind them | [architecture.md](../architecture.md) |
| How it grows to every city in Morocco, and where to host it | [scaling.md](../scaling.md) |
| Every setting | [configuration.md](../configuration.md) |
| Running each app without Docker, tests and generated files | [development.md](../development.md) |
| Putting it on a server | [deployment.md](../deployment.md) |
| The back office, and what each decision does | [administration.md](../administration.md) |
| Authentication, errors and money in the API | [api.md](../api.md) |

## Clean up

```sh
docker compose --profile mail down
```

That stops everything; your data stays in the Docker volumes for next time. Remove the
`EMAIL_URL` line from `.env` if you no longer want Mailpit.

Welcome aboard. Marhba bik! 🎉
