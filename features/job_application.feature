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

  @wip
  Scenario: A candidate cannot apply twice for the same job offer
    Given I access the offers list page
    When I apply
    And I apply for the same job offer again
    Then I should be informed that I have already applied for this offer