Feature: Shared layout and navigation
  As a user
  I want a consistent, accessible layout with a navigation bar that shows only the pages for my role,
  plus clear success and error messages
  So that I can find features easily, even with JavaScript disabled

  # Cucumber's default browser runs no JavaScript, so every step here works without it.

  Background:
    Given "Corner Cafe" has a manager "Morgan Manager" and an employee "Sam Employee"

  Scenario: Employee moves around the app using the navigation bar
    Given I am signed in as "Sam Employee"
    Then I should see "Welcome back, Sam Employee."
    And the navigation bar should show "My upcoming shifts, Shift offers, Schedules, Request time off"
    And the navigation bar should not show "Invite an employee"
    And the navigation bar should not show "Pending swap approvals"
    When I follow "Schedules" in the navigation bar
    Then I should see "Schedules for Corner Cafe"
    When I follow "My upcoming shifts" in the navigation bar
    Then I should see "My upcoming shifts"
    When I follow "Home" in the navigation bar
    Then I should see "Team"

  Scenario: Owner sees the pages for running the business
    Given "Alex Owner" is the owner of "Corner Cafe"
    And I am signed in as "Alex Owner"
    Then the navigation bar should show "Schedules, Pending swap approvals, Invite an employee, Weekly labor summary"
    And the navigation bar should not show "My upcoming shifts"
    When I follow "Weekly labor summary" in the navigation bar
    Then the page heading should be "Weekly labor summary"

  Scenario: Manager reaches the review pages from the navigation bar
    Given I am signed in as "Morgan Manager"
    When I follow "Pending swap approvals" in the navigation bar
    Then the page heading should be "Pending Swap Approvals"
    And I should see "No swaps are waiting for approval."
    When I follow "Time-off requests" in the navigation bar
    Then the page heading should be "Time-Off Requests"

  Scenario: Signing out is confirmed
    Given I am signed in as "Sam Employee"
    When I press "Sign out"
    Then I should see "You have signed out."
    And the navigation bar should show "Register a business, Sign in"

  Scenario: A failed sign-in shows a clear error
    When I visit the sign-in page
    And I sign in as "sam-employee@example.com" with password "wrong-password"
    Then I should see "Invalid email or password."
