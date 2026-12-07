# 2. Server-rendered HTML that works without JavaScript

**Status:** Accepted

## Context

Story 14 requires a consistent, accessible layout that works even with JavaScript disabled and meets
WCAG 2.1 AA. ShiftDesk's users include hourly staff checking shifts on older phones. The team also tests
every story with Cucumber and Capybara, and tests that need a real browser to run JavaScript are slower and
less reliable.

## Decision

Every page is plain HTML built on the server with Rails ERB views. Actions that change data use ordinary
forms and `button_to`, so they work as normal HTTP requests. JavaScript (import maps and Turbo) may only
improve a page that already works without it, such as the browser asking you to confirm a delete.

## Consequences

- Every page works with only a keyboard, with a screen reader, and with JavaScript turned off.
- Cucumber runs on Capybara's fast default driver, with no headless browser in CI.
- Error and success messages come back as server-rendered flash messages, so they are always announced.
- Interactions that need no page reload, such as live updates when a coworker accepts a shift, are out of
  scope. Users reload the page to see changes.
- Confirmation prompts (for example before deleting a shift) only appear when JavaScript is on, so a
  destructive action must be safe to run without one.

**Summary:** In the context of an accessible scheduling app used on all kinds of devices, facing the need to
work without JavaScript and to stay easy to test, we decided for server-rendered HTML with plain forms to
achieve accessibility and reliable acceptance tests, accepting no live updates without a page reload.
