# kmch-screening-db

<!-- kmch-stack:start -->
> Part of the **KMCH stack**. How the repos fit together: [stack overview](https://github.com/Panoppar/kmch-bi/blob/main/docs/stack.md). Related repos are listed at the end of this page.
<!-- kmch-stack:end -->

The KMCH Screening database schema and migrations: MySQL 8, versioned with
[golang-migrate](https://github.com/golang-migrate/migrate). This repo owns the
schema only — no application code. It's deliberately framework/language agnostic
(plain numbered `.sql` files + a small CLI) so more than one backend service can
depend on it without being tied to any one backend's stack.

**Scope note:** the admin/staff reporting app and its backend have been dropped
from this project entirely (separate decision) — there is intentionally no
`admin_audit_log` table or any other admin-only schema here.

## Migration strategy

- Every change to the schema is a new, sequentially-numbered pair of files in
  `migrations/`: `NNNNNN_description.up.sql` and `NNNNNN_description.down.sql`.
  **Never edit a migration that has already been applied anywhere** (including
  just locally) — add a new one instead. Migrations are an append-only log.
- golang-migrate tracks the currently-applied version in its own
  `schema_migrations` table, created automatically on first run. `up` applies
  every migration newer than that version, in order; it's always safe to run
  again (already-applied migrations are skipped).
- Every `up` migration has a matching `down` migration that reverses it, so a
  bad migration can be rolled back in production, not just in dev.
- One migration = one logical change (ideally one table). Keep them small;
  it's much easier to review and roll back "add booking_handoffs" than
  "add 6 tables and 2 alters".
- A consuming backend **never** runs raw `CREATE TABLE`/`ALTER TABLE` itself —
  it only ever points its connection string at a database this repo's
  migrations have already been run against. Schema changes happen here, in a
  PR to this repo, reviewed like code.
- To add a column/table later: `make new name=add_xyz`, edit the generated
  pair, test with `make up` / `make migrate-down-1` locally, open a PR.

## Current schema

| Table | Purpose |
| --- | --- |
| `screenings` | One row per submitted screening; `answers_json`/`care_plan_json` are the source of truth, other columns are denormalized for reporting |
| `screening_domain_results` | Per-health-area result (tone: good/watch/act/info) |
| `screening_packages` | Packages the engine recommended for a screening |
| `flag_routes` | Where each red-flag code routes to — the one table a hospital admin edits directly, no deploy needed |
| `screening_flags` | Red flags raised, with `routed_to` copied from `flag_routes` at creation time (never rewritten later) |
| `screening_drafts` | One unfinished screening per LINE user (upsert table) |
| `booking_handoffs` | One-time hand-off token (hashed) + status, bridging to the separate booking system |

See each migration file for column-level detail and the `kmch-screening-backend`
repo's `docs/HANDOFF.md` for how these map to the API.

## Running it locally

```bash
cp .env.example .env   # then set DB_PASSWORD and DB_ROOT_PASSWORD
make up                # starts MySQL in docker and applies every migration
make migrate-version
make down              # stop (add `volumes=1` to also delete the data)
```

Any backend can then connect with
`mysql://<DB_USER>:<DB_PASSWORD>@localhost:3306/kmch_screening`, or from the
same docker network with `tcp(mysql:3306)`. `kmch-screening-backend`'s
compose files include this repo's `docker-compose.yml`, so there is one
definition of the database.

### Without make (Windows PowerShell)

Each target is a single command, run in this folder (set `$dsn` once:
`$dsn = "mysql://kmch:<DB_PASSWORD>@tcp(mysql:3306)/kmch_screening"`):

| make | docker compose |
|---|---|
| `make up` | `docker compose up -d --wait mysql; docker compose run --rm migrate` |
| `make migrate-up` | `docker compose run --rm migrate` |
| `make migrate-version` | `docker compose run --rm migrate -path /migrations -database $dsn version` |
| `make migrate-down-1` | `docker compose run --rm migrate -path /migrations -database $dsn down 1` |
| `make migrate-down` | `docker compose run --rm migrate -path /migrations -database $dsn down -all` |
| `make new name=x` | `docker run --rm -v "${PWD}/migrations:/migrations" migrate/migrate:v4.18.1 create -ext sql -dir /migrations -seq x` |
| `make down` | `docker compose down` (add `-v` to delete the data) |

## Branches: main is production, dev has the development defaults

- `main` is deployment-ready: no default passwords; CI applies every
  migration up, all the way down and up again on a fresh MySQL.
- `dev` is `main` plus `dev/.env.dev`, fixed throwaway passwords for a local
  database: `docker compose --env-file dev/.env.dev up -d`. Never use it for
  a real database.
- Work goes to `main` (feature branch → pull request); `main` is merged into
  `dev`, never the other way. A check on `main` fails if dev-only files or
  default passwords appear there.

## Adding a second consuming backend later

Point its connection string at the same database (same host/port in the same
environment, or a replica). Do not let a second backend bring its own
migrations for this schema — if it needs new tables or columns, that change
belongs in this repo so there's one history both backends agree on.

<!-- kmch-stack-repos:start -->
## Related repositories

Part of the KMCH stack; see the [stack overview](https://github.com/Panoppar/kmch-bi/blob/main/docs/stack.md) for how they fit together, ports and the order to start them in.

| Repo | What |
|---|---|
| [kmch-screening-frontend](https://github.com/Panoppar/kmch-screening-frontend) | Patient screening app (LINE LIFF) and satisfaction survey |
| [kmch-screening-backend](https://github.com/Panoppar/kmch-screening-backend) | Screening API |
| [kmch-screening-db](https://github.com/Panoppar/kmch-screening-db) (this repo) | Screening database migrations (golang-migrate) |
| [kmch-screening-engine](https://github.com/Panoppar/kmch-screening-engine) | Shared scoring engine and types for the app and the API |
| [csvdyn](https://github.com/Panoppar/csvdyn) | Desktop app that de-identifies hospital CSV exports on the staff PC |
| [kmch-admin](https://github.com/Panoppar/kmch-admin) | Staff upload page: lands csvdyn output in the warehouse |
| [kmch-bi](https://github.com/Panoppar/kmch-bi) | Data warehouse (bronze/silver/gold), pipeline and Metabase dashboards |
| [ML](https://github.com/Panoppar/ML) | Area clustering and priority models on the warehouse |
| [VM_Hardening](https://github.com/Panoppar/VM_Hardening) (private) | Front door (Caddy + Coraza WAF, HTTPS), monitoring and server hardening |
<!-- kmch-stack-repos:end -->
