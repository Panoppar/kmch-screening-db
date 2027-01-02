# Works with GNU make on Linux, macOS and Windows (Git Bash). No make? Every
# target is one docker compose command: see "Without make" in README.md.
-include .env
export
# Git Bash on Windows would otherwise rewrite /migrations into a Windows path.
export MSYS_NO_PATHCONV := 1

MIGRATE_IMG := migrate/migrate:v4.18.1
DSN = mysql://$(DB_USER):$(DB_PASSWORD)@tcp(mysql:3306)/$(DB_NAME)
MIGRATE = docker compose run --rm migrate -path /migrations -database "$(DSN)"

.PHONY: up down migrate-up migrate-down migrate-down-1 migrate-version new logs ps

## Start MySQL and apply every migration.
up:
	docker compose up -d --wait mysql
	docker compose run --rm migrate

## Stop and remove the stack. Add volumes=1 to also wipe the database.
down:
	docker compose down $(if $(volumes),-v,)

## Apply all pending migrations (MySQL must already be running: `make up` first).
migrate-up:
	docker compose run --rm migrate

## Roll back every migration (destructive).
migrate-down:
	$(MIGRATE) down -all

## Roll back exactly one migration.
migrate-down-1:
	$(MIGRATE) down 1

## Show which migration version is currently applied.
migrate-version:
	$(MIGRATE) version

## Scaffold a new pair of migration files: make new name=add_some_table
new:
	docker run --rm -v "$(CURDIR)/migrations:/migrations" $(MIGRATE_IMG) create -ext sql -dir /migrations -seq $(name)

logs:
	docker compose logs -f mysql

ps:
	docker compose ps
