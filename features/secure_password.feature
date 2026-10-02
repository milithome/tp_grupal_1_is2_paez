@wip
Feature: Secure Password
  In order to add a security layer to authentication
  As a Job Vacancy admin
  I want strong passwords

  Background:
    Given I access the signup page

  Scenario: US4-01 Password meets all requirements
    When I signup with password "Abcd123$"
    Then I was successfully registered

  Scenario: US4-02 Password is less than 8 characters long
    When I signup with password "Abcd123"
    Then I should see an error message

  Scenario: US4-03 Password does not contain uppercase letters
    When I signup with password "abcd123$"
    Then I should see an error message

  Scenario: US4-04 Password does not contain lowercase letters
    When I signup with password "ABCD123$"
    Then I should see an error message

  Scenario: US4-05 Password does not contain numbers
    When I signup with password "Abcdefg$"
    Then I should see an error message

  Scenario: US4-06 Password does not contain special characters
    When I signup with password "Abcd1234"
    Then I should see an error message
    