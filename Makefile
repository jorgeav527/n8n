# Container Naming Definitions
DEV_CONTAINER=n8n_app
PROD_CONTAINER=n8n_app_prod
WORKFLOW_DIR=./local-files/workflows
PROD_ENV_PATH=/home/dev-tech/n8n-production-secrets/.env

.PHONY: dev-up dev-down dev-export prod-deploy prod-import help

help:
	@echo "Available lifecycle commands:"
	@sed -n 's/^##//p' ${MAKEFILE_LIST} | column -t -s ':' |  sed -e 's/^/ /'

## [DEV]
dev-up:
	@echo "🚀 Starting development stack..."
	docker compose -f docker-compose.dev.yml --profile dev up -d

## [DEV]
dev-down:
	@echo "🛑 Stopping development stack..."
	docker compose -f docker-compose.dev.yml --profile dev down

## [DEV]
dev-export:
	@echo "🧹 Flushing obsolete JSON blueprints..."
	@mkdir -p $(WORKFLOW_DIR)
	@rm -f $(WORKFLOW_DIR)/*.json
	@echo "📥 Dumping active schemas from local container environment..."
	@docker exec -u node $(DEV_CONTAINER) n8n export:workflow --separate --output=/files/workflows/
	@echo "✅ State successfully written to $(WORKFLOW_DIR)"

## [PROD]
prod-deploy:
	@echo "🏗️  Inspecting infrastructure layer state..."
	@docker compose -f docker-compose.prod.yml --env-file $(PROD_ENV_PATH) up -d

## [PROD]
prod-import: prod-deploy
	@echo "🔄 Importing fresh blueprints seamlessly into production database..."
	@docker exec -u node $(PROD_CONTAINER) n8n import:workflow --separate --input=/files/workflows/
	@echo "✨ Live execution pipelines successfully hot-swapped!"
