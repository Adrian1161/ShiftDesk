# ShiftDesk user guide

ShiftDesk keeps a small team's weekly schedule in one place. This guide explains how to do each task, by
role. You only see the menu links for the things your role can do.

**Open ShiftDesk:** <https://shiftdesk-green-team-61f700afc78e.herokuapp.com>

- [Getting started](#getting-started)
- [Owners](#owners)
- [Managers](#managers)
- [Employees](#employees)
- [Messages you may see](#messages-you-may-see)
- [Accessibility](#accessibility)
- [In development](#in-development)

## Getting started

### Roles

| | Owner | Manager | Employee |
|---|:-:|:-:|:-:|
| See published schedules | ✓ | ✓ | ✓ |
| Start a new week, see drafts, add, edit or delete shifts, publish a week | ✓ | ✓ | |
| Set my weekly availability | | ✓ | ✓ |
| See my upcoming shifts, offer or accept a shift swap | | ✓ | ✓ |
| Approve or reject a shift swap | ✓ | ✓ | |
| Request, edit or cancel my time off | | ✓ | ✓ |
| Approve or deny time off | | ✓ | |
| Invite employees, change roles and pay, remove staff | ✓ | | |
| Weekly labor summary | ✓ | | |

You can belong to more than one business, with a different role in each. The menu always matches your role
at the business you are looking at.

### Register a new business (owners)

1. Open ShiftDesk and choose **Register a business**.
2. Enter the **Business name**, **Your name**, **Email**, a **Password** and the **Password confirmation**.
3. Choose **Create business**. You are signed in as the owner and see "Your business is ready."

### Join a business you were invited to

1. Open the link in your invitation email. Links work for 7 days and only once.
2. If you are new to ShiftDesk, enter **Your name**, **Choose a password** and **Password confirmation**.
   If you already have an account, just enter **Your password**.
3. Choose **Join business**. You see "You joined *business name*." and start as an employee.

### Sign in and out

- **Sign in:** choose **Sign in**, enter your email and password, and choose **Sign in**.
- **Sign out:** choose **Sign out** at the top right of any page.

### Find your way around

The top of every page shows the business name, who is signed in, and the menu. **Home** is your business
page, which lists the team. A message under the menu confirms each action (green) or explains what went
wrong (red).

## Owners

### Invite an employee

1. Choose **Invite an employee** in the menu.
2. Enter the **Employee email** and choose **Send invitation**.
3. The employee gets an email with a link to join. They start as an employee; you can change their role
   afterwards.

You can't invite someone who is already on the team.

### Change someone's role or hourly rate

1. Choose **Home**. Each team member has their own form.
2. Pick a **Role** (employee or manager) and enter the **Hourly rate** (0 or more).
3. Choose **Save changes**. You see "Employee updated."

### Remove someone who has left

On **Home**, choose **Remove *name***. This happens straight away, with no "are you sure?" step. Their
shifts stay on the schedule but are no longer assigned to anyone, so a manager can reassign them. You can't
remove the owner.

### See the weekly labor summary

1. Choose **Weekly labor summary**.
2. Pick any date in the week you want under **Week containing** and choose **Show week**.
3. The table shows each person's scheduled hours and cost (hours × hourly rate), plus the week's totals.

Only published weeks are counted. If the week isn't published yet, you see "No published schedule for this
week."

### Schedules and swaps

Owners can do everything managers do with schedules and shift swaps: start a new week, see drafts, add,
edit and delete shifts, publish, and approve or reject swaps. See [Managers](#managers).

## Managers

### Find a week's schedule

Choose **Schedules** and pick a week. A **Draft** week is only visible to managers and owners; a
**Published** week is visible to everyone.

### Start a new week

1. Choose **Schedules**.
2. Under **Start a new week**, pick any day in the week you want in **Week containing**. Weeks always start
   on Monday, so any day of that week works.
3. Choose **Start week**. The new week opens as a **Draft**, ready for shifts.

You can't start a week that has already ended. If the week already exists, ShiftDesk opens it instead.

### Add a shift

1. Open the week and choose **Create Shift**.
2. Enter the **Date**, **Start Time** and **End Time**, and choose who to assign under **Assign Employee**.
3. Choose **Create Shift**.

ShiftDesk stops you if the end time is before the start time, or if the employee already has a shift at
that time.

### Change or delete a shift

Open the week, find the shift under its day, and choose **Edit** (change the times or the employee, then
save) or **Delete** (if your browser asks you to confirm, choose OK).

### Publish a week

Open a draft week and choose **Publish schedule**. Employees can see it straight away, and its shifts
appear in each person's **My upcoming shifts**.

### Approve or reject a shift swap

When an employee offers a shift and a coworker accepts it, the swap waits for you.

1. Choose **Pending swap approvals**. Each row shows the date, time, who offered the shift and who
   accepted it.
2. If accepting would double-book the coworker, a yellow **Warning** in their row lists the clashing shifts.
3. Choose **Approve** to give the shift to the coworker, or **Deny** to keep it with the original employee.

ShiftDesk won't approve a swap that would give the coworker overlapping shifts; it shows which shifts clash
instead.

### Approve or deny time off

1. Choose **Time-off requests**. Pending requests from your team show **Approve** and **Deny**.
2. Choose **Approve** or **Deny**. The employee sees the new status.

If the employee is already scheduled during those dates, approval is blocked and the message lists the
shifts that clash. Move or reassign those shifts first, or deny the request.

Managers can also request, edit and cancel their own time off, set their availability and swap shifts, like employees.

## Employees

### Set your availability

Tell ShiftDesk when you can usually work each week. **Shift offers** only shows shifts that fit these times,
so add them before looking for shifts to pick up.

1. Choose **My availability**.
2. Under **Add a time**, pick the **Day**, and the times **From** and **To**, then choose **Add time**.
3. Repeat for each day you can work. You can add more than one time on the same day (for example, a morning
   and an evening), as long as they don't overlap.

To take a time away, choose **Remove** next to it. The end time must be after the start time.

### See your upcoming shifts

Choose **My upcoming shifts**. You see your future shifts from published weeks. Shifts in a week that
hasn't been published yet don't appear.

### Offer a shift to a coworker

1. In **My upcoming shifts**, choose **Offer to a coworker** next to the shift.
2. The shift shows "Offered, waiting for a coworker to accept." When someone accepts it, it shows who.
3. The shift stays yours until a manager approves the swap.

You can only offer your own shifts that haven't started, and each shift can only be offered once at a time.

### Take a coworker's shift

1. Choose **Shift offers**. You only see shifts that fit your [availability](#set-your-availability), don't
   fall on your time off, and don't clash with your own shifts. If the list is empty, check your
   availability first.
2. Choose **Accept**. The shift becomes yours once a manager approves it. It's listed under
   **Shifts you accepted** until then.

If someone else takes it first, you see "This shift is no longer up for grabs."

### Request time off

1. Choose **Request time off**.
2. Pick the **Business** (if you work at more than one), the **Start date** and the **End date**.
3. Choose **Submit request**. It is saved as **Pending**.

Dates can't be in the past, and the end date can't be before the start date.

### Check your time-off requests

Choose **Time-off requests** to see each request's status (**Pending**, **Approved**, **Denied** or
**Cancelled**) and who reviewed it.

### Change or cancel a time-off request

While a request is still **Pending**, you can change it or take it back:

- **Change the dates:** choose **Edit** next to the request, pick the new **Start date** and **End date**,
  and choose **Save changes**. It stays **Pending**, and your manager sees the new dates.
- **Cancel it:** choose **Cancel request**. It is marked **Cancelled** straight away, with no "are you
  sure?" step, and your manager can no longer approve or deny it.

Once a manager has approved or denied a request, it can't be changed. Submit a new request instead.

## Messages you may see

| Message | What it means |
|---|---|
| Please sign in first. | Your session ended, or you opened a page without signing in. Sign in and try again. |
| Invalid email or password. | Check both and try again. |
| You are not authorized to access this page | That page is for another role (for example, swap approvals are for managers). |
| The page you were looking for doesn't exist | The page belongs to a business you aren't part of, or the item was deleted. |
| This employee has an overlapping shift in this time window. | The employee is already working then. Pick another time or person. |
| This availability overlaps an existing window | You already have a time on that day that covers part of it. Remove or change the old one first. |
| You can't start a week that has already ended. | Pick a date in this week or a later one. |
| Shift is already offered to your coworkers | You (perhaps in another tab) already offered this shift. |
| This shift no longer fits your availability, time off, or existing shifts. | Something changed since you opened Shift offers. Reload the page. |
| Cannot approve … due to overlapping assigned shifts: … | Approving would double-book someone. The clashing shifts are listed. |
| This swap request is no longer awaiting approval. | Another manager already approved or rejected it. |
| Only pending requests can be edited or cancelled. | A manager already approved or denied that time-off request, or you cancelled it. |
| This request has changed. Please check its current status. | The time-off request changed (perhaps in another tab, or a manager reviewed it) while you were editing. Check the list and try again. |
| Email already belongs to this business | That person is already on your team. |
| This invitation is invalid or has already been used. | The link expired (after 7 days) or was already used. Ask the owner for a new invitation. |

## Accessibility

- Every page works without JavaScript and with only a keyboard. Press **Tab** on any page to reveal **Skip
  to main content**.
- The current page is marked in the menu for screen readers as well as visually.
- Statuses such as Draft, Published, Pending, Approved, Denied and Cancelled are always written out, never shown by
  colour alone.
- Text and buttons meet WCAG AA colour contrast, and pages reflow on a phone without sideways scrolling.

## In development

- **Invitation emails on the live site** *(in development)*. Sending invitation emails from the live site
  is still being set up. For now, invitations are saved but no email goes out, so the owner can ask a
  developer for the invitation link.
