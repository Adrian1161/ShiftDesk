# 3. Heroku with PostgreSQL in production, SQLite in development and test

**Status:** Accepted

## Context

The Definition of Done requires every increment to be deployed to production. The Rails 8 default is
SQLite everywhere, deployed with Kamal to a server the team would have to run. The course gives us
Heroku. Heroku's filesystem is temporary: anything written to disk, including a SQLite database, is lost
whenever the app restarts or is deployed.

## Decision

- **Production** runs on Heroku (stack heroku-24) with the Heroku Postgres add-on. `config/database.yml`
  reads the connection from `DATABASE_URL`, and the `pg` gem is only installed in the production group.
- **Development and test** keep SQLite, so a fresh clone needs no database server.
- The Procfile's release step runs `bin/rails db:prepare`, so migrations run on every deploy before the new
  version starts.
- Heroku deploys `main` automatically, but only after GitHub Actions CI passes ("Wait for CI to pass").

## Consequences

- No server to maintain. Every merge into `main` that passes CI is live within minutes.
- Schema changes deploy themselves through the release step. A failed migration stops the release and the
  old version keeps running.
- Development and production use different databases, so SQL that only one of them supports can pass
  locally and fail in production. Stick to ActiveRecord queries, and watch the first deploy after a
  migration.
- Kamal's `config/deploy.yml` is a leftover placeholder and is not used.
- Setup and troubleshooting are in the [deployment guide](../deployment.md).

**Summary:** In the context of deploying every increment, facing Heroku's temporary filesystem, we decided
for Heroku with Postgres in production and SQLite locally to achieve hands-off, automatic deploys with
persistent data, accepting that development and production run different databases.
