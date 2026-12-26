.DEFAULT_GOAL := help
.PHONY: help up down logs ps db-shell clean build

help: ## Show available commands
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  %-10s %s\n", $$1, $$2}'

up: ## Build and start everything
	docker compose up --build --detach --wait

down: ## Stop everything (keeps the data)
	docker compose down

logs: ## Follow the logs
	docker compose logs --follow

ps: ## Show container status
	docker compose ps

db-shell: ## Open psql inside the database container
	docker compose exec db sh -c 'psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"'

clean: ## Stop everything and DELETE the database
	docker compose down --volumes

build: ## Build the backend locally (needs the .NET 10 SDK)
	dotnet build backend/Fellakte.slnx
