Feature: Offer and accept shift swaps
  As an employee
  I want to offer one of my upcoming shifts for a coworker to take, and to accept a coworker's offer
  So that we can cover for each other, pending manager approval

  Background:
    Given today is "2026-11-04 12:00"
    And "Corner Cafe" has a manager "Morgan Manager" and an employee "Sam Employee"
    And "Casey Coworker" is also an employee of "Corner Cafe"
    And "Corner Cafe" has a draft schedule for the week of "2026-11-02"
    And "Sam Employee" works on "2026-11-05" from "09:00" to "17:00"
    And the schedule for the week of "2026-11-02" is published

  Scenario: Employee offers an upcoming shift
    Given I am signed in as "Sam Employee"
    When I follow "My upcoming shifts"
    And I press "Offer to a coworker"
    Then I should see "Your shift on Thursday, Nov 5 at 9:00 AM is offered to your coworkers."
    And I should see "Offered, waiting for a coworker to accept"
    And I should not see a "Offer to a coworker" button

  Scenario: Coworker accepts an offer, pending manager approval
    Given "Sam Employee" has offered the shift on "2026-11-05"
    And I am signed in as "Casey Coworker"
    When I follow "Shift offers"
    Then I should see "Sam Employee"
    When I press "Accept"
    Then I should see "You accepted the shift on Thursday, Nov 5 at 9:00 AM. It becomes yours once a manager approves it."
    And I should see "from Sam Employee: waiting for manager approval"
    And I should see "No coworkers are offering shifts right now."

  Scenario: Employee sees who accepted their shift
    Given "Sam Employee" has offered the shift on "2026-11-05"
    And "Casey Coworker" has accepted the shift on "2026-11-05"
    And I am signed in as "Sam Employee"
    When I follow "My upcoming shifts"
    Then I should see "Accepted by Casey Coworker, waiting for manager approval"

  Scenario: Employees do not see their own offers
    Given "Sam Employee" has offered the shift on "2026-11-05"
    And I am signed in as "Sam Employee"
    When I follow "Shift offers"
    Then I should see "No coworkers are offering shifts right now."
