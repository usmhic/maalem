# Contributing to Maalem

Thank you for helping. Bug reports, fixes, translations, documentation and new features
are all welcome. For a larger change, open an issue first so we can agree on the approach
before you spend time on it.

By taking part you agree to follow the [code of conduct](CODE_OF_CONDUCT.md).

## New here?

Start with the [tutorial](docs/tutorial/README.md): in an afternoon you run the platform,
follow one booking from search to payment, and make your first change through the API, the
web app and the tests.

## Using AI tools

You are welcome to. [AGENTS.md](AGENTS.md) gives coding agents (and people) the commands,
rules and map they need; Claude Code reads it through [CLAUDE.md](CLAUDE.md) and GitHub
Copilot through [.github/copilot-instructions.md](.github/copilot-instructions.md).

- You are responsible for what you submit: review it, run the checks, and make sure you
  understand every line.
- Say in the pull request when an AI tool wrote a substantial part of the change.
- Never paste secrets, real personal data or private information into a prompt.

## Set up

Follow [docs/development.md](docs/development.md). In short:

```sh
make install
make lint typecheck test
```

The quickest way to see your change in the whole stack is `docker compose up --build`.

## Branches

- `main` holds released versions and only receives merges from `dev`.
- `dev` is where work comes together. Branch from it and open your pull request against it.
- Name your branch after the change: `feat/…`, `fix/…`, `docs/…`, `refactor/…`, `test/…`,
  `ci/…` or `chore/…`.

## Commits

Use [Conventional Commits](https://www.conventionalcommits.org/), in the imperative, with
the app as scope when it helps:

```
feat(api): let professionals pause their profile
fix(web): keep the search filters after signing in
docs: explain CMI test cards
chore(deps): update Django to 6.1.5
```

Keep the subject under about 72 characters, and explain the why in the body when it is
not obvious.

## Before opening a pull request

- `make lint typecheck test` passes. CI runs the same checks, plus the Docker stack.
- New behaviour has tests: pytest for the API, Vitest for web logic, widget tests for the
  mobile app.
- If you changed the API, run `make openapi` and commit the schema and the regenerated types.
- If you changed a text, add it in French and Arabic, in the web app and the mobile app.
- UI changes work from 360 px wide to desktop, in French and in Arabic (right to left),
  with a keyboard, and include screenshots in the pull request.
- Changes that users or deployers notice are listed under "Unreleased" in
  [CHANGELOG.md](CHANGELOG.md).
- No breaking change to the API, environment variables or data without a migration path
  and a "Breaking" note in the changelog.
- No secrets, real personal data or production URLs in code, tests or screenshots.

Fill in the pull request template: what changed, before and after, and how you tested it.

## Translations

French is the reference language. Arabic texts live next to the French ones:
`apps/web/src/lib/i18n/ar.ts`, `apps/mobile/lib/l10n/app_ar.arb`, and the `_ar` fields of
the API's reference data and notification texts. Corrections from native speakers are
especially welcome.

## Releases

The maintainer releases by merging `dev` into `main`, moving the "Unreleased" changelog
entries under the new version and tagging `vX.Y.Z` on `main`. The tag publishes the Docker
images; `dev` is then brought level with `main`.

## License

By contributing, you agree that your contributions are licensed under the
[GNU Affero General Public License v3.0 or later](LICENSE), like the rest of the project.
