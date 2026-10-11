Feature: Application Form
  In order to get a job
  As a candidate
  I want to apply to an offer

  Background:
    Given only a "Web Programmer" offer exists in the offers list
    Given I logged with email "applicant@test.com" and password "Abcd123$"
    Given I access the offers list page

  Rule: Mandatory fields
    Scenario: AF1 - Apply with valid data
    When I apply with name "Pepito", surname "Perez", email "Pepito@email.com", and birthdate "2000-01-01"
    Then I should see a confirmation message

    Scenario: AF2 - Blank field error
    When I apply with name ""
    Then I should see an error message

    Scenario: AF3 - Whitespace error
    When I apply with surname " "
    Then I should see an error message

    Scenario: AF4 - Invalid email format
    When I apply with email "invalid-email"
    Then I should see an error message
    
    Scenario: AF5 - Another invalid email format
    When I apply with email "applicant@123"
    Then I should see an error message

    Scenario: AF6 - Apply with invalid format (YYYY-MM-DD) for date of birth
    When I apply with birthdate "01-01-2000"
    Then I should see an error message
    
    Scenario: AF7 - Apply with uppercase letters in email
    When I apply with email "APPLICANT@TEST.COM"
    Then I should receive a mail with offerer info
      
  Rule: Applying to job offers
    Scenario: AF8 - Apply more than once to the same offer with the same email
    Given I apply to the "Web Programmer" offer with email "nicopaez@test.com"
    When I apply to the "Web Programmer" offer with email "nicopaez@test.com"
    Then I should see an error message

    Scenario: AF9 - Apply to two different offers with the same email
    Given a "DevOps Engineer" offer exists in the offers list
    And I apply to the "Web Programmer" offer with email "nicopaez@test.com"
    When I apply to the "DevOps Engineer" offer with email "nicopaez@test.com"
    Then I should receive two mails with offerer info
   
    Scenario: AF10 - Apply to the same offer with insensitive case email
    Given I apply with email "applicant@test.com"
    When I apply with email "APPLICANT@TEST.COM"
    Then I should see an error message
