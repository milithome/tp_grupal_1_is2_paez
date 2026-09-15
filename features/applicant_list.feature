Feature: Applicant List
  In order to assess all candidates that applied
  As a job offerer
  I want to see the applicant list for each of my offers

  Background:
    Given I am logged in as job offerer
    And only a "Web Programmer" offer exists in the offers list
    When I access my offers

  Scenario: AL1 - There is an applicant
    Given an applicant has applied to the "Web Programmer" offer
    When I view the applicants to the "Web Programmer" offer
    Then I should see the applicant's details

  Scenario: AL2 - There are no applicants
    When I view the applicants to the "Web Programmer" offer
    Then I should be informed that there are no applicants

  Scenario: AL3 - There are multiple applicants
    Given someone applied with the email "dario_perez@gmail.com"
    And someone applied with the email "juan_fernandez@gmail.com"
    When I view the applicants to the "Web Programmer" offer
    Then I see the applicant with email "dario_perez@gmail.com" listed
    And I see the applicant with email "juan_fernandez@gmail.com" listed
  
  Scenario: AL4 - Cannot view applicants from another user's offers
    Given a "Web Designer" offer from another user exists in the offers list
    When I access the other offer's list of applicants
    Then I should be informed that I'm not allowed to view those applicants

