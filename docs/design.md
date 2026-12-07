# System Design: ShiftDesk

## System Architecture

ShiftDesk is a server-rendered Ruby on Rails 8.1 app. It uses SQLite in development and test and
PostgreSQL on Heroku in production. Setup is in the [development guide](development.md) and production in
the [deployment guide](deployment.md).

### Main models

| Model | What it represents |
|---|---|
| **User** | A person who can sign in: name, email and password (stored with `has_secure_password`). A user has no role by themselves. |
| **Business** | One team or workplace. Everything else is kept separate per business. |
| **Membership** | Joins a User to a Business and holds their `role` there (owner, manager or employee) and `hourly_rate`. One person can belong to several businesses with a different role in each. |
| **Invitation** | An owner's invite for an email address to join their business. The link is signed, lasts 7 days and works once. |
| **ScheduleWeek** | One week of a business's schedule, starting on a Monday, either `draft` or `published`. |
| **Shift** | A work slot in a week (start and end time) assigned to a Membership. One person's shifts can't overlap. |
| **SwapRequest** | An employee offering one of their shifts: `offered`, then `accepted` by a coworker, then `approved` or `rejected` by a manager. |
| **TimeOffRequest** | A date range a Membership asks to be off: `pending`, then `approved` or `denied` by a manager, or `cancelled` by the person who asked. A `lock_version` column stops an edit from overwriting a change made at the same time. |
| **Availability** | A weekly window when a Membership can work (day of week, start and end time). Managers and employees enter it on **My availability**, and shift offers only show shifts that fit it. |

The `Employee` table in the ERD is left over from the first version of the app. Roles now live on
Membership, and no page uses `Employee` any more; only `spec/models/access_policy_spec.rb` still creates
one.

## Diagrams

The diagrams below are written in [Mermaid](https://mermaid.js.org/), which GitHub draws automatically when you view this file.
To export one as an image (for slides or a report), paste it into <https://mermaid.live> and download a PNG or SVG.

### 1. Architecture overview

A standard server-rendered Rails app. Every page is plain HTML built on the server, so the app works with JavaScript turned off.

```mermaid
flowchart LR
    browser["Web browser<br/>(employee, manager, owner)"]

    subgraph rails["Rails 8.1 app (Puma web server)"]
        direction LR
        routes["Routes<br/>config/routes.rb"]
        controllers["Controllers<br/>require_login, role checks,<br/>business scoping"]
        models["Models<br/>validations and rules"]
        views["ERB views<br/>shared layout, role-based nav bar,<br/>flash messages"]
    end

    db[("Database<br/>SQLite in development and test")]

    browser -- "HTTP request" --> routes --> controllers
    controllers <--> models
    models <--> db
    controllers --> views
    views -- "HTML page" --> browser
```

### 2. Data model (entity-relationship diagram)

Generated from the real models by [rails-erd](https://github.com/voormedia/rails-erd). **Do not edit it by hand.** After changing a model or adding a migration, regenerate it from the project folder (in WSL):

```bash
bundle exec erd                        # docs/diagrams/erd.mmd (Mermaid source)
bundle exec erd --generator=graphviz   # docs/diagrams/erd.png (image, needs Graphviz installed)
```

![ShiftDesk entity-relationship diagram](diagrams/erd.png)

Key points:

- A **User** joins a **Business** through a **Membership**, which holds their `role` (owner, manager or employee) and `hourly_rate`. One person can belong to several businesses with a different role in each.
- Shifts, swap requests, time off and availability all belong to a **Membership**, not directly to a User. That keeps each business's data separate.
- A **SwapRequest** points at two memberships: the `requester` who offers the shift and the `taker` who accepts it.

### 3. Who can do what (roles)

Every page checks the signed-in person's role **at the business being viewed**. Pages for another business return "not found".

| Action | Employee | Manager | Owner |
|---|:-:|:-:|:-:|
| See published schedules | ✓ | ✓ | ✓ |
| Start a new week, see drafts, create/edit/delete shifts, publish a week | | ✓ | ✓ |
| See my upcoming shifts, offer or accept a shift swap | ✓ | ✓ | |
| Approve or reject a swap | | ✓ | ✓ |
| Set my weekly availability | ✓ | ✓ | |
| Request, edit or cancel my time off | ✓ | ✓ | |
| Approve or deny time off | | ✓ | |
| Invite employees, change roles and hourly rates, remove staff | | | ✓ |
| Weekly labor summary | | | ✓ |

### 4. Navigation bar by role

The nav bar shows only the pages a person may use. It is built in `app/helpers/navigation_helper.rb`.

```mermaid
flowchart TB
    visitor(["Signed out"]) --> reg["Register a business"] & signin["Sign in"]

    employee(["Employee"]) --> home1["Home"] & up1["My upcoming shifts"] & offers1["Shift offers"] & avail1["My availability"] & sched1["Schedules"] & tor1["Request time off"] & tol1["Time-off requests"]

    manager(["Manager"]) --> home2["Home"] & up2["My upcoming shifts"] & offers2["Shift offers"] & avail2["My availability"] & sched2["Schedules"] & appr2["Pending swap approvals"] & tor2["Request time off"] & tol2["Time-off requests"]

    owner(["Owner"]) --> home3["Home"] & sched3["Schedules"] & appr3["Pending swap approvals"] & inv3["Invite an employee"] & labor3["Weekly labor summary"]
```

### 5. Status lifecycles

**Schedule week**: employees only see a week after it is published.

```mermaid
stateDiagram-v2
    [*] --> draft: manager creates the week
    draft --> draft: manager adds, edits or deletes shifts
    draft --> published: manager publishes
    published --> [*]
```

**Shift swap request**

```mermaid
stateDiagram-v2
    [*] --> offered: employee offers their own upcoming shift
    offered --> accepted: a coworker at the same business accepts
    accepted --> approved: manager approves (shift moves to the coworker)
    accepted --> rejected: manager rejects (shift stays with the original employee)
    approved --> [*]
    rejected --> [*]
```

A shift can only have one open (offered or accepted) swap at a time. The database enforces this with a unique index.

**Time-off request**

```mermaid
stateDiagram-v2
    [*] --> pending: employee submits dates (not in the past, end not before start)
    pending --> approved: manager approves (blocked if it overlaps the employee's shifts)
    pending --> pending: employee edits the dates
    pending --> denied: manager denies
    pending --> cancelled: employee cancels
    approved --> [*]
    denied --> [*]
    cancelled --> [*]
```

Only a pending request can be edited or cancelled. Once it is approved, denied or cancelled, it can't change.

### 6. Shift swap, step by step

```mermaid
sequenceDiagram
    actor Sam as Sam (employee)
    actor Riley as Riley (coworker)
    actor Morgan as Morgan (manager)
    participant App as ShiftDesk

    Sam->>App: "Offer to a coworker" on My upcoming shifts
    App-->>Sam: Swap saved as offered
    Riley->>App: Opens Shift offers, clicks Accept
    App-->>Riley: Swap is now accepted, waiting for manager
    Morgan->>App: Opens Pending swap approvals, clicks Approve
    App->>App: Mark swap approved and reassign the shift to Riley
    App-->>Morgan: "Swap request approved successfully."
    Note over Sam,Riley: The shift now appears in Riley's upcoming shifts, not Sam's
```

### 7. How every page request is checked

```mermaid
sequenceDiagram
    actor User as Browser
    participant C as Controller
    participant DB as Database

    User->>C: GET /businesses/7/schedule_weeks
    alt not signed in
        C-->>User: Redirect to Sign in
    else signed in
        C->>DB: Find business 7 among the user's own businesses
        alt not a member of business 7
            C-->>User: 404 Not found
        else member, but role not allowed
            C-->>User: Redirect with an error message
        else allowed
            C->>DB: Load the data for that business only
            C-->>User: HTML page with the nav bar for their role
        end
    end
```

### 8. Continuous integration

Every pull request runs these checks on GitHub Actions (`.github/workflows/ci.yml`). A pull request should only be merged when all of them pass.

```mermaid
flowchart LR
    pr["Push or pull request"] --> scan["Security scans<br/>Brakeman, bundler-audit,<br/>importmap audit"]
    pr --> lint["Style check<br/>RuboCop"]
    pr --> test["Tests<br/>RSpec and Cucumber"]
    scan & lint & test --> merge{"All green?"}
    merge -- yes --> ok["Ready to merge into main"]
    merge -- no --> fix["Fix and push again"]
```
