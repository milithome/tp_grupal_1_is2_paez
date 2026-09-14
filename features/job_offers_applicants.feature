Feature: Job Offers Applicants
  In order to contact applicants
  As a job offerer
  I want a list of applicants per job offer

  Background:
    Given I am logged in as job offerer
    And only a "Web Programmer" offer exists in the offers list

  Scenario: View applicants to an offer
    Given an applicant has applied to the "Web Programmer" offer
    When I access my offers
    And I view the applicants to the "Web Programmer" offer
    Then I should see the applicant's details


  Scenario: View an offer with no applicants
    When I access my offers
    And I view the applicants to the "Web Programmer" offer
    Then I should be informed that there are no applicants

  @wip
  Scenario: Cannot view applicants from another user's offers
    Given a "Web Designer" offer from another user exists in the offers list
    When I access the other offer's list of applicants
    Then I should be informed that I'm not allowed to view those applicants