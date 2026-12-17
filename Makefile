# Checks for every part of the repository, the same ones CI runs.
#   make lint typecheck test build
# Each target also exists per app: make api-test, make web-lint, make mobile-test...
# The API's tests need PostgreSQL: DATABASE_URL (see docs/development.md).

.PHONY: help install lint format format-check typecheck test build openapi \
	api-install api-lint api-format api-format-check api-typecheck api-test api-openapi \
	web-install web-lint web-format web-typecheck web-test web-build web-api-types \
	mobile-install mobile-lint mobile-format mobile-typecheck mobile-test \
	example-install example-typecheck docker up down seed

API := cd apps/api &&
WEB := cd apps/web &&
MOBILE := cd apps/mobile &&
EXAMPLE := cd examples/book-a-pro &&

help: ## List the targets
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-18s %s\n", $$1, $$2}'

install: api-install web-install mobile-install example-install ## Install every app's dependencies
lint: api-lint web-lint mobile-lint ## Lint everything (includes the format check)
format: api-format web-format mobile-format ## Format everything
format-check: api-format-check web-lint mobile-lint ## Check formatting without changing files
typecheck: api-typecheck web-typecheck mobile-typecheck example-typecheck ## Type-check everything
test: api-test web-test mobile-test ## Run every test suite
build: web-build docker ## Build the web app and the Docker images
openapi: api-openapi web-api-types ## Export the API schema and regenerate the clients' types

api-install:
	$(API) uv sync --locked
api-lint: api-format-check
	$(API) uv run ruff check .
api-format:
	$(API) uv run ruff format . && uv run ruff check --fix .
api-format-check:
	$(API) uv run ruff format --check .
api-typecheck:
	$(API) MAALEM_ENV=test uv run mypy .
api-test:
	$(API) MAALEM_ENV=test uv run pytest --cov --cov-report=term
api-openapi:
	$(API) MAALEM_ENV=test uv run python manage.py export_openapi ../../openapi/openapi.json

web-install:
	$(WEB) pnpm install --frozen-lockfile
web-lint:
	$(WEB) pnpm lint
web-format:
	$(WEB) pnpm format
web-typecheck:
	$(WEB) pnpm check
web-test:
	$(WEB) pnpm test
web-build:
	$(WEB) pnpm build
web-api-types:
	$(WEB) pnpm api:types
	$(EXAMPLE) pnpm api:types

mobile-install:
	$(MOBILE) flutter pub get
mobile-lint:
	$(MOBILE) dart format --output=none --set-exit-if-changed lib test tool
mobile-format:
	$(MOBILE) dart format lib test tool
mobile-typecheck:
	$(MOBILE) flutter analyze
mobile-test:
	$(MOBILE) flutter test

example-install:
	$(EXAMPLE) pnpm install --frozen-lockfile
example-typecheck:
	$(EXAMPLE) pnpm typecheck

docker: ## Build the Docker images
	docker compose build
up: ## Start the whole stack on http://localhost:8080
	docker compose up -d --build
down: ## Stop the stack (data is kept in volumes)
	docker compose down
seed: ## Load the demo accounts, professionals and bookings into the stack
	docker compose run --rm api python manage.py seed_demo
