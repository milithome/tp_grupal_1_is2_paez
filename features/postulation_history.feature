Feature: Postulation history
  In order see the applications that i applied to
  As an applicant
  I want to access my postulation history

  Background:
    Given I am logged in with my email "Pepito@email.com"
    And a "Web Programmer" offer exists in the offers list
    And a "Web Developer" offer exists in the offers list
    And today is "2026-05-05"

  @wip
  Scenario: PH6-01 There are no applications
    When I access the postulation history
    Then I should see message telling me I have not applied
  @wip
  Scenario: PH6-02 There are applications
    When I apply with name "Pepito", surname "Perez", email "Pepito@email.com", and birthdate "2000-01-01"
    And I access the postulation history
    Then I should see my postulation for "Web Programmer" with date "2026-05-05"
  @wip
  Scenario: PH6-03 Applications are ordered from newest to oldest.
    Given I applied to "Web Programmer" on "2026-05-04" with mail "Pepito@email.com"
    Given I applied to "Web Developer" on "2026-05-05" with mail "Pepito@email.com"
    When I access my applications history
    Then I should see my postulation for "Web Developer" as the 1st postulation in the history
    And I should see my postulation for "Web Programmer" as the 2nd postulation in the history
