Feature: Offer and accept shift swaps
  As an employee
  I want to offer one of my upcoming shifts for a coworker to take, and to accept a coworker's offer
  So that we can cover for each other, pending manager approval

  Background:
    Given today is "2026-11-04 12:00"
    And "Sam Employee" and "Casey Coworker" are employees of "Corner Cafe"
    And "Sam Employee" has a published shift on "2026-11-05" from "09:00" to "17:00"
    And "Casey Coworker" has weekly availability on "Thursday" from "09:00" to "17:00"

  Scenario: Employee offers an upcoming shift
    Given "Sam Employee" has their upcoming shifts open
    When I press "Offer to a coworker"
    Then I should see "Your shift on Thursday, Nov 5 at 9:00 AM is offered to your coworkers."
    And I should see "Offered, waiting for a coworker to accept"
    And I should not see a "Offer to a coworker" button

  Scenario: Coworker accepts an offer, pending manager approval
    Given "Sam Employee" has offered the shift on "2026-11-05"
    And "Casey Coworker" has the shift offers page open
    When I press "Accept"
    Then I should see "You accepted the shift on Thursday, Nov 5 at 9:00 AM. It becomes yours once a manager approves it."
    And I should see "from Sam Employee: waiting for manager approval"

  Scenario: Employee sees who accepted their shift
    Given "Sam Employee" has offered the shift on "2026-11-05"
    And "Casey Coworker" has accepted the shift on "2026-11-05"
    When "Sam Employee" has their upcoming shifts open
    Then I should see "Accepted by Casey Coworker, waiting for manager approval"

  Scenario: Employees do not see their own offers
    Given "Sam Employee" has offered the shift on "2026-11-05"
    When "Sam Employee" has the shift offers page open
    Then I should see "No shift offers fit your availability, time off, and schedule."

  Scenario: Employee cannot offer the same shift twice
    Given "Sam Employee" has their upcoming shifts open
    But "Sam Employee" has offered the shift on "2026-11-05" in another tab
    When I press "Offer to a coworker"
    Then I should see "Shift is already offered to your coworkers"

  Scenario: Coworker cannot take a shift someone else accepted first
    Given "Sam Employee" has offered the shift on "2026-11-05"
    And "Casey Coworker" has the shift offers page open
    But another coworker accepts the shift on "2026-11-05" first
    When I press "Accept"
    Then I should see "This shift is no longer up for grabs."
