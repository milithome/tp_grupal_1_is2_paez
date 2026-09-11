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

  @wip
  Scenario: A candidate cannot apply with an invalid email format
    Given I access the offers list page
    When I apply with email "applicant@123"
    Then I should be informed that email is not valid



