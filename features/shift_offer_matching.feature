Feature: See shift offers that fit my schedule
  As an employee
  I want to see offers that fit my availability and time off
  So that I can pick up shifts I can work

  Background:
    Given today is "2026-11-04 12:00"
    And "Sam Employee" and "Casey Coworker" are employees of "Corner Cafe"
    And "Sam Employee" has a published shift on "2026-11-05" from "09:00" to "17:00"
    And "Sam Employee" has offered the shift on "2026-11-05"

  Scenario: A matching offer is visible
    Given "Casey Coworker" has weekly availability on "Thursday" from "09:00" to "17:00"
    When "Casey Coworker" has the shift offers page open
    Then I should see "Sam Employee"
    And I should see "Thursday, Nov 5, 2026"

  Scenario: Only matching offers are visible
    Given "Jamie Coworker" is also an employee of "Corner Cafe"
    And "Jamie Coworker" has a published shift on "2026-11-06" from "09:00" to "17:00"
    And "Jamie Coworker" has offered the shift on "2026-11-06"
    And "Casey Coworker" has weekly availability on "Thursday" from "09:00" to "17:00"
    When "Casey Coworker" has the shift offers page open
    Then I should see "Sam Employee"
    And I should not see "Jamie Coworker"

  Scenario: An offer outside availability is hidden
    Given "Casey Coworker" has weekly availability on "Thursday" from "10:00" to "17:00"
    When "Casey Coworker" has the shift offers page open
    Then I should not see "Sam Employee"
    And I should see "No shift offers fit your availability, time off, and schedule."

  Scenario Outline: An offer on a time-off date is hidden
    Given "Casey Coworker" has weekly availability on "Thursday" from "09:00" to "17:00"
    And "Casey Coworker" has "<status>" time off on "2026-11-05"
    When "Casey Coworker" has the shift offers page open
    Then I should not see "Sam Employee"
    And I should see "No shift offers fit your availability, time off, and schedule."

    Examples:
      | status   |
      | pending  |
      | approved |

  Scenario: An offer overlapping an existing shift is hidden
    Given "Casey Coworker" has weekly availability on "Thursday" from "09:00" to "17:00"
    And "Casey Coworker" has a published shift on "2026-11-05" from "12:00" to "18:00"
    When "Casey Coworker" has the shift offers page open
    Then I should not see "Sam Employee"
    And I should see "No shift offers fit your availability, time off, and schedule."

  Scenario: An old page cannot accept an offer after time off is requested
    Given "Casey Coworker" has weekly availability on "Thursday" from "09:00" to "17:00"
    And "Casey Coworker" has the shift offers page open
    And "Casey Coworker" has "pending" time off on "2026-11-05"
    When I press "Accept"
    Then I should see "This shift no longer fits your availability, time off, or existing shifts."