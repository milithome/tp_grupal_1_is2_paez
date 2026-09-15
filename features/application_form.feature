Feature: Application Form
  In order to contact the applicants
  As a job offerer
  I want the applicants to leave their contact info

  Background:
    Given only a "Web Programmer" offer exists in the offers list
    Given I access the offers list page

  Rule: Mandatory fields
    @wip
    Scenario: AF1 - Apply with valid data
    When I apply with name "Pepito", surname "Perez", email "Pepito@email.com", and birthdate "2000-01-01"
    Then I should see a confirmation message

    @wip
    Scenario: AF2 - Blank field error
    When I apply with name ""
    Then I should see an error message

    @wip
    Scenario: AF3 - Whitespace error
    When I apply with surname " "
    Then I should see an error message

    @wip
    Scenario: AF4 - Invalid email format
    When I apply with email "invalid-email"
    Then I should see an error message
    
    @wip
    Scenario: AF5 - Another invalid email format
    When I apply with email "applicant@123"
    Then I should see an error message

    @wip
    Scenario: AF6 - Apply with invalid format (YYYY-MM-DD) for date of birth
    When I apply with birthdate "01-01-2000"
    Then I should see an error message
    
    @wip
    Scenario: AF7 - Apply with uppercase letters in email
    When I apply with email "APPLICANT@TEST.COM"
    Then I should receive a mail with offerer info
      
  Rule: Applying to job offers
    @wip
    Scenario: AF8 - Apply more than once to the same offer with the same email
    Given I apply to the "Web Programmer" offer with email "nicopaez@test.com"
    When I apply to the "Web Programmer" offer with email "nicopaez@test.com"
    Then I should see an error message

    @wip
    Scenario: AF9 - Apply to two different offers with the same email
    Given a "DevOps Engineer" offer exists in the offers list
    And I apply to the "Web Programmer" offer with email "nicopaez@test.com"
    When I apply to the "DevOps Engineer" offer with email "nicopaez@test.com"
    Then I should receive two mails with offerer info
   
    @wip
    Scenario: AF10 - Apply to the same offer with insensitive case email
    Given I apply with email "applicant@test.com"
    When I apply with email "APPLICANT@TEST.COM"
    Then I should see an error message
