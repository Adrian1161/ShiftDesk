
# User Stories

## Story 1 (Essential):
I as an Owner want to be able to register my business and invite employees so that my team can use ShiftDesk.

### Acceptance Criteria:
Business is registered successfully, and the Owner is able to invite employees to join the business.

## Story 2 (Essential):
I as an Employee want to be able to enter my weekly availability so that I am scheduled when I can work.

### Acceptance Criteria:
Employee is able to enter and save their weekly availability successfully.

## Story 3 (Essential):
I as a Manager want to be able to create and assign shifts for a week so that every position is covered.

### Acceptance Criteria:
Manager is able to create shifts for a selected week and assign employees to those shifts.

## Story 4 (Essential):
I as a Manager want to be able to publish a week's schedule so that employees can see it.

### Acceptance Criteria:
Manager is able to publish a weekly schedule, and Employees are able to view the published schedule.

## Story 5 (Essential):
I as an Employee want to be able to see my upcoming shifts so that I know when to work.

### Acceptance Criteria:
Employee is able to view their upcoming shifts, including the dates and times they are scheduled to work.

## Story 6 (Essential):
As an employee, I want to offer one of my upcoming shifts for a coworker to take, and to accept a coworker's offer, so that we can cover for each other, pending manager approval.

### Acceptance Criteria:
Employee is able to offer an assigned shift to a coworker, and the shift swap requires Manager approval before it is finalized.

## Story 7 (Error Handling):
I as a Manager want to be stopped from assigning overlapping shifts to one employee so that the schedule is valid.

### Acceptance Criteria:
When a Manager attempts to assign overlapping shifts to the same Employee, the system prevents the assignment and displays an error message.

## Story 8 (Error Handling):
I as an Employee want a clear error to be displayed if my time-off dates are invalid so that I can fix them.

### Acceptance Criteria:
When an Employee enters a time-off request with an end date before the start date or a date in the past, an error message is displayed and the invalid request is not submitted.

## Story 9 (Error Handling):
I as an Employee want to be denied access to another business's data and manager-only pages so that information stays private.

### Acceptance Criteria:
When an Employee attempts to access another business's data or a manager-only page without permission, access is denied.

## Story 10 (Stretch):
As an owner, I want a weekly labor summary page showing each employee's scheduled hours (from their assigned shifts) and cost, plus the week's totals, so that I can control costs.

### Acceptance Criteria:
Owner is able to view a summary of the total labor hours scheduled for a selected week.

## Story 11 (Essential):
As an owner, I want to change an employee's role, set their hourly rate and remove employees who have left so that my team's records stay up to date.

### Acceptance Criteria:
I am the owner, when I change an employee's role, set a valid hourly rate (0 or more) or remove an employee, then the change is saved with a success message, while an invalid rate or an attempt to remove myself shows an error instead.

## Story 12 (Essential):
As a manager, I want to approve or reject a shift swap that a coworker has accepted, with the shift reassigned on approval, so that the official schedule stays correct.

### Acceptance Criteria:
I am a manager viewing an accepted swap in my business, when I approve or reject it, then the shift is reassigned to the coworker on approval or stays with the original employee on rejection, and both employees see the result.

## Story 13 (Essential):
As a manager, I want to edit and delete shifts I have created so that I can fix mistakes and handle changes.

### Acceptance Criteria:
I am a manager viewing a shift I created, when I edit or delete it, then the change appears on every schedule, while an end time before the start time or an overlapping assignment shows an error and saves nothing.

## Story 14 (Essential, GUI):
As a user, I want a consistent, accessible layout with a navigation bar that shows only the pages for my role, plus clear success and error messages, so that I can find features easily, even with JavaScript disabled.

### Acceptance Criteria:
I am on any page, with or without JavaScript, then I see the shared layout with a navigation bar showing only my role's pages and a success or error message after each action, and the page passes a WCAG AA accessibility check.

## Story 15 (Essential):
As an employee, I want to see only the open shift offers that fit my availability and don't fall on my time off so that I only pick up shifts I can work.

### Acceptance Criteria:
I am signed in as an employee, when I open Shift Offers, then I see only offers that fall within my availability, are not on my time-off dates and don't overlap my existing shifts, or a message saying that none fit.

## Story 16 (Essential):
As an employee, I want to submit, edit and cancel my time-off requests so that my manager knows when I can't work.

### Acceptance Criteria:
I am signed in as an employee, when I submit, edit or cancel a pending time-off request, then it is saved as "Pending" or "Cancelled" and my manager sees the change, while a request that has already been approved or denied can no longer be changed.

## Story 17 (Error Handling):
As a manager, I want a clear error when a swap would give an employee overlapping shifts, or when someone without manager rights tries to approve a swap, so that the schedule stays valid.

### Acceptance Criteria:
Given a swap is awaiting approval, I as manager I approve it and it would give the coworker overlapping shifts, or someone without manager rights tries to approve it, then the approval is blocked with a clear error and the swap is unchanged.

## Story 18 (Essential, Error Handling):
As a manager, I want to approve or deny time-off requests, with a clear error if the time off overlaps the employee's assigned shifts, so that the schedule reflects who is actually available.

### Acceptance Criteria:
I am a manager viewing a pending time-off request, when I approve or deny it, then the employee sees it as "Approved" or "Denied," unless it overlaps their assigned shifts, in which case approval is blocked with an error listing the conflicting shifts.

## Story 19 (Error Handling):
As an employee or manager, I want to be denied access to the labor summary, and as an owner I want a clear message when I choose a week with no published schedule, so that cost data stays private and accurate.

### Acceptance Criteria:
I am an employee or manager, when I try to open the labor summary, then access is denied with no hours or costs shown, and given I am the owner, when I choose a week with no published schedule, then I see "No published schedule for this week" instead of a table of zeros or blanks.

## Story 20 (Essential, GUI):
As a user, I want every page to share one clear, consistent design, and as a developer I want an up-to-date diagram of the database, so that the app is easy to use on any screen and the data model is easy to understand.

### Acceptance Criteria:
I am on any page, on a phone or a desktop, then forms, tables, buttons and status labels share one style, text and buttons meet WCAG AA colour contrast, statuses are written out rather than shown by colour alone, and the page reflows without sideways scrolling; and the repository's design document includes an entity-relationship diagram generated from the current models.

## Story 21 (Essential):
As a manager, I want to start a new schedule week and enter my weekly availability, and as an owner I want to approve shift swaps, so that every step of scheduling can be done in the app, documented for the people who use and maintain it.

### Acceptance Criteria:
I am a manager or owner, when I choose a date under "Start a new week", then a draft week starting on that Monday opens, while a week that has already ended is refused and an existing week opens instead of a duplicate. I am a manager or employee, when I add a time on "My availability", then it is listed and shift offers only show shifts that fit it, while an end time before the start time or an overlapping time shows an error and saves nothing. I am the owner, when I approve an accepted swap, then the shift moves to the coworker. The repository has a README, a user guide, a development guide and a deployment guide that match the app.
