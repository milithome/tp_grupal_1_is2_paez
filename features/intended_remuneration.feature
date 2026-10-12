@wip
Feature: Intended remuneration
  In order to set my salary expectations for a job
  As an applicant
  i want to submit my intended remuneration when applying to a job offer

  Background:
    Given a "Web Programmer" offer exists in the offers list
    And I submit to the offer with email "applicant@test.com"

  Scenario: US10-01 Submit to a job without specifying remuneration
    When I do not specify my intended remuneration
    And I apply to the offer
    Then the intended remuneration is "1000"

  Scenario: US10-02 Submit to a job specifying remuneration
    When My intended remuneration is "5000"
    And I apply to the offer
    Then The application is succesful

  Scenario: US10-03 Maximum remuneration is 10000
    When My intended remuneration is "10001"
    And I apply to the offer
    Then I should see an error message

  Scenario: US10-04 Minimum remuneration is 1000
    When My intended remuneration is "999"
    And I apply to the offer
    Then I should see an error message

  Scenario: US10-05 Remuneration must be a number
    When My intended remuneration is "a"
    And I apply to the offer
    Then I should see an error message

  Scenario: US10-06 Email is sent to offerer with remuneration
    When My intended remuneration is "5000"
    And I apply to the offer
    Then the offerer receives an email with "5000" as my intended remuneration

  Scenario: US10-07 Email is sent to applicant with remuneration
    When My intended remuneration is "5000"
    And I apply to the offer
    Then I get an email with "5000" as my intended remuneration
