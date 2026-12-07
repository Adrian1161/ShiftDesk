# ShiftDesk

ShiftDesk is a scheduling app for small businesses with hourly staff. Managers build and publish weekly
schedules, employees see their upcoming shifts, swap shifts with coworkers and request time off, and owners
manage their team and watch labor costs.

**Live app:** <https://shiftdesk-green-team-61f700afc78e.herokuapp.com>

**Project link:** <https://github.com/users/Adrian1161/projects/1>

## What it does

| Role | Can |
|---|---|
| **Owner** | Register the business, invite employees, change roles and hourly rates, remove staff, see the weekly labor summary (hours and cost), manage schedules and approve shift swaps |
| **Manager** | Start a new week, create, edit and delete shifts, publish a week, approve or reject shift swaps, approve or deny time off, and everything an employee can do |
| **Employee** | Set weekly availability, see upcoming shifts, offer a shift to coworkers, accept a coworker's offer, request time off and edit or cancel a pending request |

Every page is plain server-rendered HTML, so the app works with JavaScript turned off. It is built to meet
WCAG 2.1 AA: keyboard and screen-reader friendly, with AA colour contrast.
The [user guide](docs/user_guide.md) explains each task step by step.

## Demo accounts

When demo data is loaded (see [deployment](docs/deployment.md#first-deploy-one-time)), the business
"Corner Cafe" has these accounts, all with the password `password123`:

| Email | Role |
|---|---|
| `owner@example.com` | Owner |
| `manager@example.com` | Manager |
| `employee@example.com` | Employee |

## Quick start (local)

Needs Ruby 4.0.10 (see `.ruby-version`). On Windows, use WSL (Ubuntu).
The full walkthrough, from installing Ruby to running every check, is in the
[development guide](docs/development.md).

```bash
git clone https://github.com/ShiftDesk-Development/ShiftDesk.git
cd ShiftDesk
bundle install
bin/rails db:setup        # creates the SQLite database and loads the demo accounts
bin/rails server          # then open http://localhost:3000
```

## Tests and checks

```bash
bundle exec rspec                      # unit and request tests
bundle exec cucumber                   # acceptance tests (user stories)
bin/rubocop                            # style
bin/brakeman && bin/bundler-audit      # security
```

A combined coverage report is written to `coverage/index.html`. The same checks run on GitHub Actions for
every pull request.

## Deployment

The app runs on Heroku with Heroku Postgres. Every merge into `main` deploys automatically once CI passes.
Setup, settings and troubleshooting are in the [deployment guide](docs/deployment.md).

## Documentation

| Document | For |
|---|---|
| [User guide](docs/user_guide.md) | People using ShiftDesk: owners, managers and employees |
| [Development guide](docs/development.md) | Developers: set up from a fresh clone, run tests and coverage, project layout, debugging tips |
| [Deployment guide](docs/deployment.md) | Taking the app to production on Heroku |
| [System design](docs/design.md) | Architecture, data model (ERD), roles, status lifecycles and sequence diagrams |
| [Architecture decisions](docs/adr/README.md) | Why ShiftDesk is built the way it is (ADRs) |
| [User stories](docs/user_stories.md) | What each story delivers and its acceptance criteria |
| [Backlog](docs/backlog.md), [planning](docs/planning.md) | Scrum artifacts |

## Tech stack

Ruby on Rails 8.1 · Ruby 4.0 · SQLite (development and test) · PostgreSQL (production) · Puma ·
Propshaft and import maps · RSpec, Cucumber and Capybara · SimpleCov · RuboCop · Brakeman ·
GitHub Actions · Heroku

## Email (invitations)

Invitations are sent by email. To send real email, set `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`,
`SMTP_PASSWORD`, `MAIL_FROM` and `APP_HOST` (the public host name). Without SMTP, emails are written to
`tmp/mails` instead of being sent.

## Team

Green Team: Adam Harrison, Adrian Estrada Jr, Ivan Reyes, Philip Savov, Yuhang Zhou.
