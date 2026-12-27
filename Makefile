.DEFAULT_GOAL := help
.PHONY: help up down logs ps db-shell clean build test migration app app-test url

help: ## Show available commands
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  %-10s %s\n", $$1, $$2}'

up: ## Build and start everything
	docker compose up --build --detach --wait
	@$(MAKE) --no-print-directory url

url: ## Show the addresses of the app
	@port=$$(docker compose port web 80 | sed 's/.*://'); \
	ip=$$(ipconfig getifaddr en0 2>/dev/null || hostname -I 2>/dev/null | awk '{print $$1}'); \
	echo "On this computer: http://localhost:$$port"; \
	if [ -n "$$ip" ]; then echo "On your phone, in the same Wi-Fi: http://$$ip:$$port"; fi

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

test: ## Run all tests in Docker, against a separate database
	docker compose --profile test build tests && docker compose run --rm tests

build: ## Build the backend locally (needs the .NET 10 SDK)
	dotnet build backend/Fellakte.slnx

migration: ## Create a migration, e.g. make migration name=AddVaccinations (needs the SDK)
	cd backend && dotnet tool restore && dotnet ef migrations add $(name) \
		--project src/Fellakte.Infrastructure --startup-project src/Fellakte.Api \
		--output-dir Persistence/Migrations

app: ## Develop the app in Chrome with hot reload (needs Flutter, start the backend with "make up" first)
	cd app && flutter run -d chrome --no-web-resources-cdn

app-test: ## Check and test the app (needs Flutter)
	cd app && flutter analyze && flutter test
