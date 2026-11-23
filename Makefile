# Container Naming Definitions
DEV_CONTAINER=n8n_app
PROD_CONTAINER=n8n_app_prod
WORKFLOW_DIR=./local-files/workflows
DEV_ENV_PATH ?= .env.dev
PROD_ENV_PATH ?= /home/dev-tech/n8n-production-secrets/.env

DEV_ENV_FLAG=$(if $(wildcard $(DEV_ENV_PATH)),--env-file $(DEV_ENV_PATH),)

.PHONY: dev-up dev-down dev-logs dev-export prod-deploy prod-import help

help: ## Show available lifecycle commands
	@echo "Available lifecycle commands:"
	@awk 'BEGIN {FS = ":.*## "}; /^[a-zA-Z0-9_-]+:.*## / {printf "  %-14s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

dev-up: ## Start the development stack
	@test -f $(DEV_ENV_PATH) || (echo "Missing $(DEV_ENV_PATH). Run: cp .env.dev.sample $(DEV_ENV_PATH)"; exit 1)
	@echo "🚀 Starting development stack..."
	docker compose -f docker-compose.dev.yml --env-file $(DEV_ENV_PATH) up -d

dev-down: ## Stop the development stack
	@echo "🛑 Stopping development stack..."
	docker compose -f docker-compose.dev.yml $(DEV_ENV_FLAG) down

dev-logs: ## Follow development logs
	docker compose -f docker-compose.dev.yml $(DEV_ENV_FLAG) logs -f

dev-export: ## Export dev workflows to local-files/workflows
	@echo "🧹 Flushing obsolete JSON blueprints..."
	@mkdir -p $(WORKFLOW_DIR)
	@rm -f $(WORKFLOW_DIR)/*.json
	@echo "📥 Dumping active schemas from local container environment..."
	@docker exec -u node $(DEV_CONTAINER) n8n export:workflow --separate --output=/files/workflows/
	@echo "✅ State successfully written to $(WORKFLOW_DIR)"

prod-deploy: ## Deploy production (uses PROD_ENV_PATH)
	@echo "🏗️  Inspecting infrastructure layer state..."
	@docker compose -f docker-compose.prod.yml --env-file $(PROD_ENV_PATH) up -d

prod-import: prod-deploy ## Deploy then import workflows into production
	@echo "🔄 Importing fresh blueprints seamlessly into production database..."
	@docker exec -u node $(PROD_CONTAINER) n8n import:workflow --separate --input=/files/workflows/
	@echo "✨ Live execution pipelines successfully hot-swapped!"
