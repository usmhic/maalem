# Maalem API

Django 6.1 + Django Ninja backend shared by the web, Android and iOS apps.
See the repository's [docs/](../../docs/) for architecture, setup and deployment.

```sh
uv sync                                   # install dependencies
cp .env.example .env                      # local configuration
uv run python manage.py migrate           # create tables and launch data (Tangier, categories, fees)
uv run python manage.py seed_demo         # optional demo accounts and professionals
uv run python manage.py runserver         # http://localhost:8000/api/v1/docs
uv run pytest                             # tests (needs DATABASE_URL to a PostgreSQL server)
```
