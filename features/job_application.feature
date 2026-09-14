Feature: Job Application
  In order to get a job
  As a candidate
  I want to apply to an offer

  Background:
  	Given only a "Web Programmer" offer exists in the offers list

  Scenario: Apply to job offer
    Given I access the offers list page
    When I apply
    Then I should receive a mail with offerer info

  Scenario: A candidate cannot apply twice using the same exact email
    Given I access the offers list page
    When I apply with email "applicant@test.com"
    And I apply for the same job offer with email "applicant@test.com"
    Then I should be informed that I have already applied for this offer

  Scenario: A candidate cannot apply twice using the same email with different letter casing
    Given I access the offers list page
    When I apply with email "applicant@test.com"
    And I apply for the same job offer with email "APPLICANT@TEST.COM"
    Then I should be informed that I have already applied for this offer

  Scenario: A candidate cannot apply with an invalid email format
    Given I access the offers list page
    When I apply with email "invalid-email"
    Then I should be informed email is not valid

  Scenario: A candidate under 18 cannot apply for a job offer
    Given today is "2026-08-08"
    And I access the offers list page
    When I apply with birthdate "2008-08-09"
    Then I should be informed that applicants must be at least 18 years old

  Scenario: A candidate who is exactly 18 can apply for a job offer
    Given today is "2026-08-09"
    And I access the offers list page
    When I apply with birthdate "2008-08-09"
    Then I should receive a mail with offerer info

  Scenario: A candidate cannot apply with a different invalid email format
    Given I access the offers list page
    When I apply with email "applicant@123"
    Then I should be informed email is not valid

