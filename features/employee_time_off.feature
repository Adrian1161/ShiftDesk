Feature: Employees manage their time-off requests
  As an employee
  I want to submit, edit and cancel pending time-off requests
  So my manager knows when I cannot work

  Background:
    Given today is "2026-12-01 10:00"
    And "Corner Cafe" has a manager "Morgan Manager" and an employee "Sam Employee"

  Scenario: Submit a request and show it to the manager
    Given I am signed in as "Sam Employee"
    When I follow "Request time off"
    And I select "Corner Cafe" from "Business"
    And I fill in "Start date" with "2026-12-15"
    And I fill in "End date" with "2026-12-17"
    And I press "Submit request"
    Then I should see "Time-off request submitted."
    Given I am signed in as "Morgan Manager"
    When I visit the time-off requests page
    Then I should see a time-off request for "Sam Employee" from "2026-12-15" to "2026-12-17" with status "Pending"

  Scenario: Edit a pending request and show the new dates to the manager
    Given "Sam Employee" has a pending time-off request from "2026-12-15" to "2026-12-17"
    And I am signed in as "Sam Employee"
    When I visit the time-off requests page
    And I follow "Edit" for "Sam Employee"'s time-off request
    And I fill in "Start date" with "2026-12-20"
    And I fill in "End date" with "2026-12-22"
    And I press "Save changes"
    Then I should see "Time-off request updated."
    Given I am signed in as "Morgan Manager"
    When I visit the time-off requests page
    Then I should see a time-off request for "Sam Employee" from "2026-12-20" to "2026-12-22" with status "Pending"

  Scenario: Cancel a pending request and show the cancellation to the manager
    Given "Sam Employee" has a pending time-off request from "2026-12-15" to "2026-12-17"
    And I am signed in as "Sam Employee"
    When I visit the time-off requests page
    And I press "Cancel request" for "Sam Employee"'s time-off request
    Then I should see "Time-off request cancelled."
    Given I am signed in as "Morgan Manager"
    When I visit the time-off requests page
    Then I should see a time-off request for "Sam Employee" from "2026-12-15" to "2026-12-17" with status "Cancelled"
    And I should not see a "Approve" button
    And I should not see a "Deny" button

  Scenario Outline: An employee cannot change a reviewed request
    Given "Sam Employee" has a pending time-off request from "2026-12-15" to "2026-12-17"
    And I am signed in as "Morgan Manager"
    When I visit the time-off requests page
    And I press "<decision>" for "Sam Employee"'s time-off request
    Given I am signed in as "Sam Employee"
    When I visit the time-off requests page
    Then I should see a time-off request for "Sam Employee" from "2026-12-15" to "2026-12-17" with status "<status>"
    And I should not see edit or cancel actions for "Sam Employee"'s time-off request

    Examples:
      | decision | status   |
      | Approve  | Approved |
      | Deny     | Denied   |