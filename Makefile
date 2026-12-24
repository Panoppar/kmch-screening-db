include .env
export

MIGRATE_IMG := migrate/migrate:v4.18.1
DSN := mysql://$(DB_USER):$(DB_PASSWORD)@tcp(mysql:3306)/$(DB_NAME)

.PHONY: up down migrate-up migrate-down migrate-down-1 migrate-version new logs ps

## Start MySQL and apply every migration.
up:
	docker compose up -d mysql
	docker compose run --rm migrate

## Stop and remove the stack. Add volumes=1 to also wipe the database.
down:
	docker compose down $(if $(volumes),-v,)

## Apply all pending migrations (MySQL must already be running: `make up` first).
migrate-up:
	docker compose run --rm migrate

## Roll back every migration (destructive).
migrate-down:
	docker run --rm --network kmch-screening-db_default -v $(PWD)/migrations:/migrations:ro $(MIGRATE_IMG) \
		-path /migrations -database "$(DSN)" down -all

## Roll back exactly one migration.
migrate-down-1:
	docker run --rm --network kmch-screening-db_default -v $(PWD)/migrations:/migrations:ro $(MIGRATE_IMG) \
		-path /migrations -database "$(DSN)" down 1

## Show which migration version is currently applied.
migrate-version:
	docker run --rm --network kmch-screening-db_default -v $(PWD)/migrations:/migrations:ro $(MIGRATE_IMG) \
		-path /migrations -database "$(DSN)" version

## Scaffold a new pair of migration files: make new name=add_some_table
new:
	docker run --rm -v $(PWD)/migrations:/migrations $(MIGRATE_IMG) create -ext sql -dir /migrations -seq $(name)

logs:
	docker compose logs -f mysql

ps:
	docker compose ps
