Feature: Enter weekly availability
  As an employee
  I want to enter my weekly availability
  So that I am scheduled when I can work

  Background:
    Given "Sam Employee" and "Casey Coworker" are employees of "Corner Cafe"

  Scenario: Employee adds a time they can work
    Given "Sam Employee" has their availability page open
    When I add availability on "Monday" from "09:00" to "17:00"
    Then I should see "Added Monday 9:00 AM to 5:00 PM."
    And my weekly times should list "Monday" from "9:00 AM" to "5:00 PM"

  Scenario: Employee cannot add a time that ends before it starts
    Given "Sam Employee" has their availability page open
    When I add availability on "Monday" from "17:00" to "09:00"
    Then I should see "End time must be after the start time"
    And I should see "You haven't added any times yet"

  Scenario: Employee cannot add a time that overlaps one they already have
    Given "Sam Employee" has weekly availability on "Monday" from "09:00" to "17:00"
    And "Sam Employee" has their availability page open
    When I add availability on "Monday" from "12:00" to "20:00"
    Then I should see "This availability overlaps an existing window"

  Scenario: Employee removes a time they can no longer work
    Given "Sam Employee" has weekly availability on "Monday" from "09:00" to "17:00"
    And "Sam Employee" has their availability page open
    When I press "Remove"
    Then I should see "Removed Monday 9:00 AM to 5:00 PM."
    And I should see "You haven't added any times yet"

  Scenario: Adding availability shows shift offers that fit it
    Given today is "2026-11-04 12:00"
    And "Casey Coworker" has a published shift on "2026-11-05" from "09:00" to "17:00"
    And "Casey Coworker" has offered the shift on "2026-11-05"
    And "Sam Employee" has their availability page open
    When I add availability on "Thursday" from "08:00" to "18:00"
    And I follow "See shift offers"
    Then I should see "Casey Coworker"

  Scenario: Owners do not set availability
    Given "Alex Owner" is the owner of "Corner Cafe"
    And I am signed in as "Alex Owner"
    When I go to the availability page for "Corner Cafe"
    Then I should see "Only managers and employees set their availability."
