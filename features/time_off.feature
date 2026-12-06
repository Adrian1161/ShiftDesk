Feature: Time-off requests
    As an employee or manager
    I want to submit and review time-off requests
    So that time off is tracked and conflicts with scheduled shifts are prevented

    Background:
        Given "Corner Cafe" has a manager "Morgan Manager" and an employee "Sam Employee"

    Scenario: Employee submits a valid time-off request
        Given I am signed in as "Sam Employee"
        When I follow "Request time off"
        And I select "Corner Cafe" from "Business"
        And I fill in "Start date" with "2026-12-15"
        And I fill in "End date" with "2026-12-17"
        And I press "Submit request"
        Then I should see "Time-off request submitted."
        When I visit the time-off requests page
        Then I should see a time-off request for "Sam Employee" from "2026-12-15" to "2026-12-17" with status "Pending"

    Scenario: Employee cannot submit time off with end date before start date
        Given I am signed in as "Sam Employee"
        When I follow "Request time off"
        And I select "Corner Cafe" from "Business"
        And I fill in "Start date" with "2026-12-17"
        And I fill in "End date" with "2026-12-15"
        And I press "Submit request"
        Then I should see "Please fix the following:"
        And I should see "End date cannot be before the start date"

    Scenario: Employee cannot submit time off in the past
        Given I am signed in as "Sam Employee"
        When I follow "Request time off"
        And I select "Corner Cafe" from "Business"
        And I fill in "Start date" with "2020-01-01"
        And I fill in "End date" with "2020-01-03"
        And I press "Submit request"
        Then I should see "Please fix the following:"
        And I should see "Start date cannot be in the past"

    Scenario: Manager approves a pending time-off request
        Given "Sam Employee" has a pending time-off request from "2026-12-15" to "2026-12-17"
        And I am signed in as "Morgan Manager"
        When I visit the time-off requests page
        And I press "Approve" for "Sam Employee"'s time-off request
        Then I should see "Time-off request approved."
        And I should see a time-off request for "Sam Employee" from "2026-12-15" to "2026-12-17" with status "Approved"

    Scenario: Manager denies a pending time-off request
        Given "Sam Employee" has a pending time-off request from "2026-12-15" to "2026-12-17"
        And I am signed in as "Morgan Manager"
        When I visit the time-off requests page
        And I press "Deny" for "Sam Employee"'s time-off request
        Then I should see "Time-off request denied."
        And I should see a time-off request for "Sam Employee" from "2026-12-15" to "2026-12-17" with status "Denied"

    Scenario: Manager cannot approve time off when the employee has an overlapping shift
        Given "Corner Cafe" has a draft schedule for the week of "2026-12-14"
        And "Sam Employee" works on "2026-12-16" from "09:00" to "17:00"
        And the schedule for the week of "2026-12-14" is published
        And "Sam Employee" has a pending time-off request from "2026-12-15" to "2026-12-17"
        And I am signed in as "Morgan Manager"
        When I visit the time-off requests page
        And I press "Approve" for "Sam Employee"'s time-off request
        Then I should see "Could not approve time-off request for Sam Employee"
        And I should see "Cannot approve time-off request due to overlapping assigned shifts"
        And I should see a time-off request for "Sam Employee" from "2026-12-15" to "2026-12-17" with status "Pending"