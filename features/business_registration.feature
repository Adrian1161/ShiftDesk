Feature: Business registration and employee invitations
  An owner can set up a business and invite an employee to join it.

  Scenario: Owner registers and an employee accepts an invitation
    Given I am on the business registration page
    When I register "Corner Cafe" as "Alex Owner" with email "alex@example.com" and password "secret123"
    Then I should see "Corner Cafe"
    And I should see "Alex Owner (owner)"
    When I invite "sam@example.com" to the business
    Then an invitation email should be sent to "sam@example.com"
    When the employee accepts the invitation as "Sam Employee" with password "employee123"
    Then I should see "Sam Employee (employee)"

  Scenario: Registering without a business name shows an error
    Given I am on the business registration page
    When I register "" as "Alex Owner" with email "alex@example.com" and password "secret123"
    Then I should see "Name can't be blank"
    And I should not see "Your business is ready."

  Scenario: Owner cannot invite someone who is already on the team
    Given "Corner Cafe" has an owner "Alex Owner" and an employee "Sam Employee"
    And I am signed in as "Alex Owner"
    When I invite "sam-employee@example.com" to the business
    Then I should see "Email already belongs to this business"

  Scenario: New employee must confirm their password to join
    Given "Corner Cafe" has an owner "Alex Owner" and an employee "Sam Employee"
    And "Alex Owner" has invited "riley@example.com" to join
    When the invitee joins as "Riley New" with password "secret123" and confirmation "different123"
    Then I should see "Password confirmation doesn't match Password"
    And I should not see "You joined Corner Cafe."

  Scenario: Someone who already has an account joins with their own password
    Given "Corner Cafe" has an owner "Alex Owner" and an employee "Sam Employee"
    And "Night Cafe" has an owner "Nora Owner" and an employee "Pat Employee"
    And "Nora Owner" has invited "sam-employee@example.com" to join
    When the invitee joins with their existing password "secret123"
    Then I should see "You joined Night Cafe."

  Scenario: Someone who already has an account cannot join with the wrong password
    Given "Corner Cafe" has an owner "Alex Owner" and an employee "Sam Employee"
    And "Night Cafe" has an owner "Nora Owner" and an employee "Pat Employee"
    And "Nora Owner" has invited "sam-employee@example.com" to join
    When the invitee joins with their existing password "wrong-password"
    Then I should see "Incorrect password."
    And I should not see "You joined Night Cafe."

  Scenario: An invitation link cannot be used twice
    Given I am on the business registration page
    When I register "Corner Cafe" as "Alex Owner" with email "alex@example.com" and password "secret123"
    And I invite "sam@example.com" to the business
    And the employee accepts the invitation as "Sam Employee" with password "employee123"
    And someone opens the same invitation link again
    Then I should see "This invitation is invalid or has already been used."
