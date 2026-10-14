Feature: Completed Offer
In order to stop receiving applications for a given offer
As a job offerer
I want to mark an offer as completed

Background:
  Given I am logged in as job offerer
  And only a "Web Programmer" offer exists in the offers list
  And I access my offers

Rule: Operation needs to be confirmed
  @wip
  Scenario: US1-01 Mark offer as completed
    When I press the button Complete
    And I confirm the operation
    Then the offer is marked as completed

  @wip
  Scenario: US1-02 Mark offer as completed can be cancelled
    When I press the button Complete
    And I cancel the operation
    Then the offer is not marked as completed

Rule: Validate the rest of the actions
  @wip
  Scenario: US1-03 Completed offer can be deleted
    When I mark the offer as completed
    And I delete it
    Then I should not see "Web Programmer" in my offers list

  @wip
  Scenario: US1-04 Completed offer cannot be edited or reactivated
    When I mark the offer as completed
    Then the Edit and Activate buttons disappear

  @wip
  Scenario: US1-05 Accessing applicants of a completed offer
    Given someone applied with the email "applicant@test.com"
    When I mark the offer as completed
    And I view the applicants to the "Web Programmer" offer
    Then I see the applicant with email "applicant@test.com" listed

Rule: Update offer visibility in other pages
  @wip
  Scenario: US1-06 Completed offers not displayed in offers list
    When I mark the offer as completed
    And I access the offers list page
    Then the offer should not be displayed

  @wip
  Scenario: US1-07 Completed offers displayed in my postulations
    Given someone applied with the email "offerer@test.com"
    When I mark the offer as completed
    And I access the postulation history
    Then I should see my postulation for "Web Programmer" as the 1st postulation in the history
