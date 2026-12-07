# 5. Optimistic locking for editing time-off requests

**Status:** Accepted

## Context

Story 16 lets employees edit or cancel their own time-off request while it is still pending. That opens a
race: an employee opens the edit form, and meanwhile a manager approves the request, or the employee
cancels it in another tab. Without a check, saving the form would quietly change the dates of a request the
manager has already approved, on dates the manager never saw.

## Decision

Add a `lock_version` column to `time_off_requests` (Rails optimistic locking). The edit form sends the
version it was loaded with in a hidden field. If the request changed in the meantime, Rails raises
`ActiveRecord::StaleObjectError`, and the controller redirects to the list with "This request has changed.
Please check its current status." Separately, only pending requests can be edited or cancelled.

## Consequences

- An approved, denied or cancelled request can't be changed by an edit form that was opened earlier.
- No database locks are held while someone has a form open, so the check works the same on SQLite and
  Postgres.
- Every write to a time-off request, including approve and deny, increases its version. Someone who
  loses the race has to reload and try again, and anything they typed in the form is lost.
- Swap requests use a different guard for the same kind of race: they check the status before changing it
  ("This swap request is no longer awaiting approval."). Ideally both should use the same approach.

**Summary:** In the context of employees editing pending time-off requests, facing a manager reviewing the
same request at the same time, we decided for optimistic locking with `lock_version` to achieve no silent
overwrites, accepting that the loser of the race has to reload and redo their edit.
