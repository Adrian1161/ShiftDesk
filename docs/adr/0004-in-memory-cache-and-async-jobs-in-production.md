# 4. In-memory cache and async jobs in production instead of Solid Cache, Queue and Cable

**Status:** Accepted

## Context

A new Rails 8 app stores its cache, background jobs and Action Cable messages in separate extra databases
(Solid Cache, Solid Queue and Solid Cable). On the first Heroku deploy the app failed to boot with "The
`cache` database is not configured", because Heroku Postgres gives us one database, not four.

ShiftDesk doesn't need any of them yet:

- It caches nothing on purpose.
- Invitation emails are sent straight away with `deliver_now`, not as background jobs.
- It has no live updates (see [ADR 2](0002-server-rendered-html-without-javascript.md)).

## Decision

In `config/environments/production.rb`, use `cache_store :memory_store` and the `:async` Active Job
adapter. `config/cable.yml` uses the `async` adapter in production, and the `database: cache` line is
removed from `config/cache.yml`. The `solid_*` gems stay installed, so switching back is a configuration
change.

## Consequences

- One database and one web dyno are enough, and the app boots on Heroku.
- The cache is cleared every time the dyno restarts, and is not shared if we ever run more than one dyno.
- A job queued with `perform_later` runs inside the web process and is lost if the dyno restarts
  before it finishes. This is acceptable only while no feature depends on background jobs.
- If we add work that must not be lost, such as reminder emails, we need to set up Solid Queue against
  Postgres (or a separate worker) and write a new record that supersedes this one.

**Summary:** In the context of running on Heroku with a single Postgres database, facing a boot failure from
Rails 8's extra Solid databases, we decided for an in-memory cache and async jobs to achieve a simple,
working deploy, accepting that cached data and queued jobs don't survive a restart.
