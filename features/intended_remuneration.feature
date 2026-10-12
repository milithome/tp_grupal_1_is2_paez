@wip
Feature: Intended remuneration
  In order to set my salary expectations for a job
  As an applicant
  i want to submit my intended remuneration when applying to a job offer

  Background:
    Given a "Web Programmer" offer exists in the offers list
    And I submit to the offer with email "Pepito@email.com"

  Scenario: US10-01 Submit to a job without specifying remuneration
    When I do not specify my intended remuneration
    And I apply
    Then the intended remuneration is 1000

  Scenario: US10-02 Submit to a job specifying remuneration
    When My intended remuneration is "5000"
    And I apply
    Then The application is succesfull

  Scenario: US10-03 Maximum remuneration is 10000
    When My intended remuneration is "10001"
    And I apply
    Then I should see an error message

  Scenario: US10-04 Minimum remuneration is 1000
    When My intended remuneration is "999"
    And I apply
    Then I should see an error message

  Scenario: US10-05 Remuneration must be a number
    When My intended remuneration is "a"
    And I apply
    Then I should see an error message
