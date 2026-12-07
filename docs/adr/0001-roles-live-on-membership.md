# 1. Roles live on Membership, not on User

**Status:** Accepted

## Context

The first version of the app stored staff in an `Employee` table. Story 1 then let an owner register a
business and invite people to join it, which raised two questions:

- One person can work at more than one business, for example a manager at one cafe and an employee at
  another.
- Every page must show only the data of the business being viewed, and refuse anyone who isn't part of it.

A single `role` column on `User` can't express "manager here, employee there", and checking each record's
business by hand on every page is easy to get wrong.

## Decision

A **Membership** joins a User to a Business and holds that person's `role` (owner, manager or employee) and
`hourly_rate` there. Shifts, swap requests, time-off requests and availability belong to a Membership, not
to a User. Controllers find the business among the signed-in user's own memberships, so a business the user
doesn't belong to returns 404 Not Found.

## Consequences

- One person can hold a different role at each business, and the menu always matches their role at the
  business they are looking at.
- Keeping each business's data separate falls out of the data model, rather than depending on every query
  remembering to filter.
- Role checks (`manages_schedule?`, owner-only pages) live in one place, on Membership.
- Queries need an extra join to reach the user's name or the business.
- The old `Employee` model is still in the schema. No page uses it, but
  `spec/models/access_policy_spec.rb` still creates one, so removing it needs a small migration and a
  spec change.

**Summary:** In the context of people working at more than one business, facing the risk of one business
seeing another's data, we decided for a Membership that carries the role and owns all scheduling records to
achieve per-business roles and data separation, accepting an extra join in most queries.
