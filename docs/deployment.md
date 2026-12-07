# Deploying ShiftDesk to Heroku

ShiftDesk runs on Heroku with one web dyno and the Heroku Postgres add-on.
Development and tests keep using SQLite; only production uses PostgreSQL.

## How production is set up

| Piece | Where | What it does |
|---|---|---|
| Ruby version | `Gemfile` (`ruby file: ".ruby-version"`) | Heroku installs the same Ruby (4.0.10) as local and CI |
| Database | `config/database.yml` | Uses the `DATABASE_URL` that Heroku Postgres sets |
| `pg` gem | `Gemfile`, production group | PostgreSQL driver (Heroku's disk is wiped on restart, so SQLite can't be used) |
| `Procfile` | repo root | `web` starts Puma; `release` runs `bin/rails db:prepare` before each new version goes live |
| HTTPS | `config/environments/production.rb` | `assume_ssl` and `force_ssl` are on; Heroku's router handles the certificate |
| Cache, jobs, Action Cable | `production.rb`, `config/cable.yml` | Run in memory, so the single Postgres database is enough |
| Email | `config/initializers/smtp.rb` | Sends through SMTP when `SMTP_HOST` is set; otherwise writes emails to `tmp/mails` (lost on restart) |

## First deploy (one time)

You need a Heroku account and the [Heroku CLI](https://devcenter.heroku.com/articles/heroku-cli).
In WSL: `curl https://cli-assets.heroku.com/install.sh | sh`, then `heroku login`.

From the project folder:

```bash
# 1. Create the app (the name must be unique across Heroku)
heroku create shiftdesk-green-team

# 2. Add a Postgres database (sets DATABASE_URL)
heroku addons:create heroku-postgresql:essential-0

# 3. Settings. APP_HOST is the app's host name, without https:// (see "Web URL" in `heroku info`)
heroku config:set SECRET_KEY_BASE="$(bin/rails secret)" APP_HOST=shiftdesk-green-team-xxxxxxxxxxxx.herokuapp.com

# 4. Deploy a branch (Heroku builds whatever is pushed to its "main")
git push heroku main

# 5. Optional: demo accounts (owner@, manager@, employee@example.com, password "password123")
heroku run "SEED_DEMO_DATA=true bin/rails db:seed"

# 6. Open it
heroku open
```

To check it is up, visit `/up`: it shows a green page when the app has booted.

### Sending real invitation emails

Without SMTP settings, invitations are saved but no email goes out. To send them, set the
`SMTP_*` settings from any SMTP provider (for example SendGrid, Mailgun or a Gmail app password):

```bash
heroku config:set SMTP_HOST=smtp.example.com SMTP_PORT=587 SMTP_USER=... SMTP_PASSWORD=... MAIL_FROM=no-reply@example.com
```

## Deploying after each merge (automatic)

The Heroku app `shiftdesk-green-team` is connected to the GitHub repository with automatic deploys from
`main` and **Wait for CI to pass before deploy** turned on. So when a pull request is merged:

1. GitHub Actions runs the checks in `.github/workflows/ci.yml` on the new `main` commit.
2. If every check passes, Heroku builds and releases that commit. If any check fails, Heroku skips it.
3. The `release` line in the `Procfile` runs any new migrations before the new version goes live.

Each deploy is listed in the Heroku dashboard under **Activity**. Don't also run `git push heroku main`
while automatic deploys are on, or an older commit could replace a newer one.

How it was set up (needs admin access to the GitHub repository):

1. Heroku dashboard → **Account settings → Applications → GitHub**: connect, and grant access to the
   GitHub organization that owns the repository (an org owner may have to approve it under the
   organization's **Settings → Third-party access**).
2. App → **Deploy → Deployment method → GitHub**: pick the organization, search `ShiftDesk`, **Connect**.
3. **Automatic deploys**: branch `main`, tick **Wait for CI to pass before deploy**,
   **Enable Automatic Deploys**.

### Deploying by hand (fallback)

If automatic deploys are off, link your clone once with `heroku git:remote -a shiftdesk-green-team`,
pull the latest `main`, check that its CI run is green on GitHub, then run `git push heroku main`.

## Troubleshooting

| Problem | Look at |
|---|---|
| Any error page | `heroku logs --tail` |
| Release failed | `heroku releases`, then `heroku releases:output <version>` |
| Database questions | `heroku pg:info`, `heroku run bin/rails console` |
| Links in invitation emails point to the wrong site | `heroku config:get APP_HOST` |

## Cost

Heroku has no free plan. An Eco dyno and the `essential-0` Postgres plan cost about $5 a month each.
Students can get Heroku credits through the GitHub Student Developer Pack.
