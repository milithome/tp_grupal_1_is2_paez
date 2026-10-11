Feature: Age Restriction
In order to contact the applicants
As a job offerer
I want the applicants to be above 18 years old

Rule: The applicant must be at least 18 years old
   Background:
     Given I logged with email "applicant@test.com" and password "Abcd123$" 
     Given only a "Web Programmer" offer exists in the offers list
     Given today is "2026-01-01"
     And I access the offers list page

   Scenario: AR1 - Allow applicant older than 18 years old
     When I apply with birthdate "1970-01-01"
     Then I should see a confirmation message

   Scenario: AR2 - Reject applicant younger than 18 years old
     When I apply with birthdate "2015-01-01"
     Then I should see an error message

    Scenario: AR3 - Allow applicant exactly 18 years old
      When I apply with birthdate "2008-01-01"
      Then I should see a confirmation message
