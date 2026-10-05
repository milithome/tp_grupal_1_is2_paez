@wip
Feature: Postulation history
  In order see the applications that i applied to
  As an applicant
  I want to access my postulation history

  Background:
    Given I am logged in with my email "Pepito@email.com"
    Given only a "Web Programmer" offer exists in the offers list

  Scenario: PH6-01 There are no applications
    When I access the postulation history
    Then I should see message telling me I have not applied

  Scenario: PH6-02 There are applications
    Given today is "2026-05-05"
    When I apply with name "Pepito", surname "Perez", email "Pepito@email.com", and birthdate "2000-01-01"
    And I access the postulation history
    Then I should see my postulation for "Web Programmer" with date "2026-05-05"
