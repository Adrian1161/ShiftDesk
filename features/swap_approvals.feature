Feature: Swap Approvals
    As a manager
        I want to review pending shift swap requests
        So that I can approve or deny employee swaps

    Background: 
        Given a business exists
        And a manager exists for the business
        And two employees belong to the business
        And a published schedule exists for the business

    Scenario: Manager views pending swap approvals
        Given a shift swap has been accepted by another employee
        When the manager visits the pending swap approvals page
        Then the manager should see the pending swap request
        And the manager should see both employees involved in the swap

    Scenario: Manager approves a pending swap
        Given a shift swap has been accepted by another employee
        When the manager approves the swap request
        Then the swap request should be approved
        And the shift should belong to the employee who accepted it

    Scenario: Owner approves a pending swap
        Given a shift swap has been accepted by another employee
        When the business owner approves the swap request
        Then the swap request should be approved
        And the shift should belong to the employee who accepted it

    Scenario: Manager rejects a pending swap
        Given a shift swap has been accepted by another employee
        When the manager rejects the swap request
        Then the swap request should be rejected
        And the shift should remain assigned to the original employee

    Scenario: Unauthenticated user cannot view pending approvals page
        Given a shift swap has been accepted by another employee
        When an unauthenticated user visits the pending swap approvals page
        Then the user should be redirected to the sign in page
    
    Scenario: Employee cannot view pending approvals page
        Given an employee is signed in
        When the employee visits the pending swap approvals page
        Then the employee should be redirected to the home page
    
    Scenario: Manager cannot approve a swap that is no longer pending
        Given a swap request has already been rejected
        When the manager tries to approve the swap request
        Then the swap request should remain rejected
        And the manager should see an alert that the swap is no longer awaiting approval

    Scenario: Manager cannot reject a swap that is no longer pending
        Given a swap request has already been approved
        When the manager tries to reject the swap request
        Then the swap request should remain approved
        And the manager should see an alert that the swap is no longer awaiting approval

    Scenario: Manager is warned that a swap would give the coworker overlapping shifts
        Given an accepted shift swap would give the coworker overlapping shifts
        When the manager visits the pending swap approvals page
        Then the manager should see the overlapping shift listed as a warning

    Scenario: Manager cannot approve a swap that would give the coworker overlapping shifts
        Given an accepted shift swap would give the coworker overlapping shifts
        When the manager tries to approve the swap request
        Then the shift should remain assigned to the original employee
        And the manager should see an error listing the overlapping shift
