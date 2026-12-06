Feature: Owner team management and labor summary
  An owner can keep employee records current and see the cost of a published schedule.

  Background:
    Given "Corner Cafe" has an owner "Alex Owner" and an employee "Sam Employee"
    And I am signed in as "Alex Owner"

  Scenario: Owner changes an employee's role and hourly rate
    When I set "Sam Employee" to manager at 20 dollars per hour
    Then I should see "Employee updated."
    And I should see "Sam Employee (manager)"

  Scenario: Owner removes a former employee
    When I remove "Sam Employee" from the team
    Then I should see "Employee removed."
    And I should not see "Sam Employee (employee)"

  Scenario: Owner sees hours and cost for a published week
    Given "Corner Cafe" has a draft schedule for the week of "2026-11-02"
    And "Sam Employee" works on "2026-11-03" from "09:00" to "17:00"
    And the schedule for the week of "2026-11-02" is published
    When I set "Sam Employee" to employee at 20 dollars per hour
    And I follow "Weekly labor summary"
    And I select the week of "2026-11-02"
    Then I should see "Sam Employee"
    And I should see "8.00"
    And I should see "$160.00"

  Scenario: Owner cannot set a negative hourly rate
    When I set "Sam Employee" to manager at -5 dollars per hour
    Then I should see "Hourly rate must be greater than or equal to 0"
    And I should see "Sam Employee (employee)"

  Scenario: Owner sees a message when no schedule is published for the selected week
    When I follow "Weekly labor summary"
    And I select the week of "2026-12-21"
    Then I should see "No published schedule for this week."

  Scenario: Non-owner cannot view the weekly labor summary
    When I press "Sign out"
    And I am signed in as "Sam Employee"
    And I visit the weekly labor summary for "Corner Cafe"
    Then I should see a forbidden response