Feature: Create and assign shifts
  As a manager
  I want to create shifts and assign employees
  So that employees know when they are scheduled

  Background:
    Given "Walmart" has a manager "Adrian Manager" and an employee "Jeff Employee"
    And "Walmart" has a draft schedule for the week of "2026-11-02"

  Scenario: Manager starts a new week
    Given today is "2026-11-04 12:00"
    And I am signed in as "Adrian Manager"
    When I start a new week containing "2026-11-12"
    Then I should see "Week of Nov 9, 2026 created as a draft."
    And I should see "Draft: employees cannot see this schedule yet."

  Scenario: Manager cannot start a week that has already ended
    Given today is "2026-11-04 12:00"
    And I am signed in as "Adrian Manager"
    When I start a new week containing "2026-10-20"
    Then I should see "You can't start a week that has already ended."

  Scenario: Starting a week that already exists opens it instead
    Given today is "2026-11-04 12:00"
    And I am signed in as "Adrian Manager"
    When I start a new week containing "2026-11-04"
    Then I should see "Week of Nov 2, 2026 already exists."

  Scenario: Employee cannot start a new week
    Given I am signed in as "Jeff Employee"
    When I go to the schedules for "Walmart"
    Then I should not see a "Start week" button

  Scenario: Manager creates and assigns a shift
    Given I am signed in as "Adrian Manager"
    When I create a shift for "Jeff Employee" on "2026-11-03" from "09:00" to "17:00"
    Then I should see "Shift created successfully."
    And "Jeff Employee" should be assigned to the shift

  Scenario: Employee cannot create a shift
    Given I am signed in as "Jeff Employee"
    When I try to open the new shift form
    Then I should see a forbidden response

  Scenario: Manager cannot create a shift with an invalid time
    Given I am signed in as "Adrian Manager"
    When I create a shift for "Jeff Employee" on "2026-11-03" from "17:00" to "09:00"
    Then I should see "Ends at must be after the start time"

  Scenario: Manager edits an existing shift
    Given I am signed in as "Adrian Manager"
    And "Jeff Employee" has a shift on "2026-11-03" from "09:00" to "17:00"
    When I edit the shift to run from "10:00" to "18:00"
    Then I should see "Shift was updated."
    And the shift should run from "10:00" to "18:00"

  Scenario: Manager deletes an existing shift
    Given I am signed in as "Adrian Manager"
    And "Jeff Employee" has a shift on "2026-11-03" from "09:00" to "17:00"
    When I delete the shift
    Then I should see "Shift was deleted."
    And the shift should no longer exist

  Scenario: Employee cannot edit an existing shift
    Given I am signed in as "Jeff Employee"
    And "Jeff Employee" has a shift on "2026-11-03" from "09:00" to "17:00"
    When I try to open the edit shift form
    Then I should see a forbidden response

  Scenario: Manager cannot update a shift with an invalid time
    Given I am signed in as "Adrian Manager"
    And "Jeff Employee" has a shift on "2026-11-03" from "09:00" to "17:00"
    When I edit the shift to run from "17:00" to "09:00"
    Then I should see "Ends at must be after the start time"