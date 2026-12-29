#!/usr/bin/env bash
# For .github/workflows/mobile-native.yml: the API with the demo data, for the simulators.
# DATABASE_URL names an empty PostgreSQL database.
set -euo pipefail
cd "$(dirname "$0")/../apps/api"
SEED_DEMO_PASSWORD=$(openssl rand -hex 12)
echo "::add-mask::$SEED_DEMO_PASSWORD"
echo "SEED_DEMO_PASSWORD=$SEED_DEMO_PASSWORD" >> "$GITHUB_ENV"
export MAALEM_ENV=development
# Without real emails: on GitHub's Macs, preparing one took longer than the app waits for an answer.
export EMAIL_URL=dummymail://
uv sync --locked --quiet
uv run python manage.py migrate --noinput > /dev/null
uv run python manage.py seed_demo --password "$SEED_DEMO_PASSWORD" > /dev/null
nohup uv run python manage.py runserver --noreload 0.0.0.0:8000 > "$RUNNER_TEMP/api.log" 2>&1 &
for _ in $(seq 40); do
  # The first real answer is the slowest: better now than in the app.
  curl --silent --fail http://localhost:8000/health/ && {
    curl --silent --output /dev/null http://localhost:8000/api/v1/providers
    exit 0
  }
  sleep 1
done
cat "$RUNNER_TEMP/api.log"
exit 1
