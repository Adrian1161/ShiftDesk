Feature: Keep each business's data private
  As an employee
  I want to be denied access to another business's data and manager-only pages
  So that information stays private

  Background:
    Given "Corner Cafe" has a manager "Morgan Manager" and an employee "Sam Employee"
    And "Night Cafe" has a manager "Nora Manager" and an employee "Pat Employee"

  Scenario: Employee sees their own business's schedules
    Given I am signed in as "Sam Employee"
    When I go to the schedules for "Corner Cafe"
    Then I should see "Schedules for Corner Cafe"

  @allow-rescue
  Scenario: Employee cannot see another business's schedules
    Given I am signed in as "Sam Employee"
    When I go to the schedules for "Night Cafe"
    Then I should see a not found response
    And I should not see "Night Cafe"

  @allow-rescue
  Scenario: Manager cannot review swaps at another business
    Given I am signed in as "Morgan Manager"
    When I go to the pending swap approvals for "Night Cafe"
    Then I should see a not found response

  Scenario: Employee cannot open the manager-only swap approvals page
    Given I am signed in as "Sam Employee"
    When I go to the pending swap approvals for "Corner Cafe"
    Then I should not see "Pending Swap Approvals"
    And I should see "You are not authorized to access this page"

  Scenario: A visitor must sign in before seeing any schedule
    When I go to the schedules for "Corner Cafe"
    Then I should see "Please sign in first."
    And I should not see "Schedules for Corner Cafe"
