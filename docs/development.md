# Development guide

How to go from a fresh clone to a running app with every check passing. For production, see the
[deployment guide](deployment.md); for how the app is built, see the [system design](design.md), and for why, the
[architecture decision records](adr/README.md).

## 1. Install the tools

ShiftDesk needs **Ruby 4.0.10** (pinned in `.ruby-version` and read by the `Gemfile`). The examples use
[rbenv](https://github.com/rbenv/rbenv); any Ruby version manager works.

**Windows:** develop inside WSL. In PowerShell run `wsl --install -d Ubuntu`, restart, open Ubuntu, and
follow the Linux steps. Keep the project inside WSL or under `/mnt/c/...`; both work.

**Linux (Ubuntu / WSL):**

```bash
sudo apt-get update
sudo apt-get install -y git curl build-essential libssl-dev libyaml-dev zlib1g-dev libffi-dev
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init - bash)"' >> ~/.bashrc
exec bash
```

**macOS:** `brew install rbenv ruby-build`, then add `eval "$(rbenv init - zsh)"` to `~/.zshrc`.

Optional: `sudo apt-get install -y graphviz` (or `brew install graphviz`) to redraw the ERD image.

You do **not** need to install SQLite or PostgreSQL: the `sqlite3` gem includes SQLite, and the `pg` gem
(used only in production) ships prebuilt.

## 2. Get the code and run it

```bash
git clone https://github.com/ShiftDesk-Development/ShiftDesk.git
cd ShiftDesk
rbenv install --skip-existing     # installs the Ruby version in .ruby-version
bundle install
bin/rails db:setup                # creates storage/development.sqlite3, loads the schema and demo data
bin/rails server                  # open http://localhost:3000
```

Sign in with a demo account (password `password123`): `owner@example.com`, `manager@example.com` or
`employee@example.com`. The demo data adds "Corner Cafe" with a draft schedule for next week.

`bin/setup` does the install and database steps in one go and then starts the server.

To start again with fresh data: `bin/rails db:reset`.

### Email in development

Invitation emails are written to `tmp/mails/` instead of being sent. Open the file to copy the invitation
link. Set the `SMTP_*` variables (see the [README](../README.md#email-invitations)) to send real email.

## 3. Run the tests and checks

Run these before opening a pull request. GitHub Actions runs the same ones (`.github/workflows/ci.yml`),
and Heroku only deploys a commit when they all pass.

| Check | Command | Must be |
|---|---|---|
| Unit and request tests | `bundle exec rspec` | 0 failures |
| Acceptance tests | `bundle exec cucumber` | all scenarios pass |
| Style | `bin/rubocop` | no offenses |
| Code security | `bin/brakeman` | no warnings |
| Gem vulnerabilities | `bin/bundler-audit` | no vulnerabilities |
| JavaScript vulnerabilities | `bin/importmap audit` | no vulnerabilities |

### Coverage

SimpleCov runs automatically with both suites and writes `coverage/index.html`. Runs within 10 minutes of
each other are merged, so running `rspec` then `cucumber` gives the **total** coverage.

The Definition of Done also needs each suite at 90% on its own. To measure one suite alone, delete the old
results first:

```bash
rm -rf coverage && bundle exec rspec      # RSpec only
rm -rf coverage && bundle exec cucumber   # Cucumber only
```

The `Personal/` folder is git-ignored and is never loaded by the app, so it doesn't affect coverage.

### Writing tests

- **Cucumber** scenarios live in `features/*.feature`, with steps in `features/step_definitions/`. Keep
  each scenario to 3–8 steps, Background included, and give every feature a happy and a sad path.
  Cucumber uses Capybara's default driver, which runs no JavaScript.
- **RSpec** tests live in `spec/models`, `spec/requests`, `spec/helpers` and `spec/views`.
- Fix "today" in date-based tests with `travel_to` (Cucumber: `Given today is "2026-11-04 12:00"`), so they
  don't start failing as real time passes.

## 4. Project layout

| Path | What's there |
|---|---|
| `app/models` | `User`, `Business`, `Membership` (a user's role and pay at one business), `ScheduleWeek`, `Shift`, `SwapRequest`, `TimeOffRequest`, `Availability`, `Invitation` |
| `app/controllers` | One controller per page area; most are nested under `/businesses/:business_id` |
| `app/views/layouts` | Shared layout, navigation bar and flash messages |
| `app/helpers/navigation_helper.rb` | Which navigation links each role sees |
| `app/assets/stylesheets/application.css` | All styles; colour contrast ratios are noted at the top |
| `config/routes.rb` | Every URL |
| `db/schema.rb`, `db/seeds.rb` | Database structure and demo data |
| `features/`, `spec/` | Cucumber and RSpec tests |
| `docs/` | Documentation, including `docs/diagrams/` (ERD) |

To redraw the entity-relationship diagram after changing a model:
`bundle exec erd` (Mermaid) and `bundle exec erd --generator=graphviz` (PNG).

## 5. Team workflow

1. Create a branch per user story from the latest `main`, named after the story (for example
   `US14-Nav-Gui`).
2. Write the failing Cucumber scenarios and RSpec tests first, then the code.
3. Open a pull request into `main`. Another team member reviews and approves it. Never commit directly
   to `main`.
4. When CI is green and the PR is merged, Heroku deploys it automatically.

## 6. Debugging tips

Problems we have already hit, and what fixed them.

| Symptom | Cause and fix |
|---|---|
| A time-based test fails only on one machine, off by several hours | The machine's time zone (e.g. WSL set to America/Chicago) differs from the app's (UTC). In tests build times with `Time.zone.parse(...)` or `date.in_time_zone`, never `Date#to_time` or `Time.parse`. |
| `bash: $'\r': command not found` when running a shell script | The file has Windows (CRLF) line endings. Save it with LF endings (VS Code: click "CRLF" in the status bar). The repo's `.gitattributes` keeps scripts in `bin/` as LF. |
| A Cucumber scenario that expects a 404 page fails with `ActiveRecord::RecordNotFound` | Cucumber raises server errors by default. Tag the scenario `@allow-rescue` so it gets the real 404 page. |
| `render_template` is undefined in a request spec | That matcher needs the `rails-controller-testing` gem, which we don't use. Check `response.body` instead. |
| `Generating image variants with libvips requires the ruby-vips gem` in logs | Harmless: the app doesn't resize images. |
| Tests or the server can't find a gem after pulling `main` | Someone changed the `Gemfile`: run `bundle install`, then `bin/rails db:migrate`. |
| Changes don't show on the live site | Check the commit's CI on GitHub (Heroku skips red commits), then `heroku releases -a shiftdesk-green-team` and `heroku logs --tail -a shiftdesk-green-team`. |
