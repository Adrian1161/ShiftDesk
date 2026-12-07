# Architecture Decision Records

Each record captures one important decision about how ShiftDesk is built, and why we made it. A record is
never rewritten after it is accepted. If a decision changes, add a new record that supersedes the old one
and update the old record's status.

| # | Decision | Status |
|---|---|---|
| [0001](0001-roles-live-on-membership.md) | Roles live on Membership, not on User | Accepted |
| [0002](0002-server-rendered-html-without-javascript.md) | Server-rendered HTML that works without JavaScript | Accepted |
| [0003](0003-heroku-with-postgres-in-production.md) | Heroku with PostgreSQL in production, SQLite in development and test | Accepted |
| [0004](0004-in-memory-cache-and-async-jobs-in-production.md) | In-memory cache and async jobs in production instead of Solid Cache, Queue and Cable | Accepted |
| [0005](0005-optimistic-locking-for-time-off-edits.md) | Optimistic locking for editing time-off requests | Accepted |

## Writing a new record

Copy an existing record, give it the next number, and fill in these sections:

- **Status:** Proposed, Accepted, or Superseded by a later record.
- **Context:** the user story or problem, and what forced a choice.
- **Decision:** what we chose, in one or two sentences.
- **Consequences:** what gets easier, and the downsides we accept.

Finish with a one-sentence summary in this form: "In the context of *use case*, facing *concern*, we
decided for *option* to achieve *quality*, accepting *downside*."
