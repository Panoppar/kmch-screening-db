# dev branch: development defaults for the screening database

This branch is `main` plus throwaway settings for a local database. **Never
deploy from it.** `main` is merged into `dev` (never the other way); new work
goes to `main` through a feature branch and pull request.

| Path | What it is |
|---|---|
| `dev/.env.dev` | Fixed passwords (kmch / root): `docker compose --env-file dev/.env.dev up -d`, then `docker compose --env-file dev/.env.dev run --rm migrate` |

kmch-screening-backend's dev-branch test stack includes this repo's
`docker-compose.yml` with its own dev passwords, so it works with this repo
on either branch.
