# syntax=docker/dockerfile:1
# Production image of the Maalem API (also used for the task worker and the scheduler).
# Build: docker build -t maalem-api:local apps/api   (or `docker compose build` from the repository root)
FROM python:3.14-slim AS build
COPY --from=ghcr.io/astral-sh/uv:0.13.15 /uv /bin/uv
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy UV_PYTHON_DOWNLOADS=never
WORKDIR /app
# Dependencies first, so code changes don't reinstall them; uv's download cache
# is kept between builds.
COPY pyproject.toml uv.lock ./
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-dev --no-install-project
COPY . .
# Static files are collected at build time; the values below are build-only placeholders.
RUN MAALEM_ENV=staging DJANGO_SECRET_KEY=build-only JWT_SECRET=build-only-build-only-build-only-0000 \
    DATABASE_URL=postgres://build@localhost/build PAYMENT_GATEWAYS=sandbox \
    .venv/bin/python manage.py collectstatic --noinput

FROM python:3.14-slim
LABEL org.opencontainers.image.title="maalem-api" \
      org.opencontainers.image.description="Maalem API: Django and Django Ninja, with the task worker and scheduler" \
      org.opencontainers.image.source="https://github.com/usmhic/maalem" \
      org.opencontainers.image.documentation="https://github.com/usmhic/maalem/blob/main/docs/deployment.md" \
      org.opencontainers.image.licenses="AGPL-3.0-or-later"
RUN groupadd --system app && useradd --system --gid app --home /app app
WORKDIR /app
COPY --from=build --chown=app:app /app /app
# Uploaded files when no S3 bucket is configured; mount a volume here.
RUN mkdir -p /app/media && chown app:app /app/media
ENV PATH="/app/.venv/bin:$PATH" PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
USER app
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s \
    CMD python -c "import urllib.request,sys; sys.exit(urllib.request.urlopen('http://127.0.0.1:8000/health/').status != 200)"
CMD ["gunicorn", "config.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "3", "--access-logfile", "-", "--forwarded-allow-ips", "*"]
