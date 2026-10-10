Feature: Birthdate on Registration
  In order to admit only adult users
  As a Job Vacancy admin
  I want users to provide their date of birth when signing up

  Background:
    Given today is "2026-01-01"
    And I access the signup page

  Rule: Only users 18 or older can register
    @wip
    Scenario: US9-01 Register a user older than 18
      When I signup with birthdate "2007-12-31"
      Then I should see a confirmation message
    @wip
    Scenario: US9-02 Register a user exactly 18 years old
      When I signup with birthdate "2008-01-01"
      Then I should see a confirmation message
    @wip
    Scenario: US9-03 Register a user younger than 18
      When I signup with birthdate "2008-01-02"
      Then I should see an error message

  Rule: Maximum age is 99
    @wip
    Scenario: US9-04 Register a user over 99 years old
      When I signup with birthdate "1926-12-31"
      Then I should see an error message
    @wip
    Scenario: US9-05 Register a user exactly 99 years old
      When I signup with birthdate "1927-01-01"
      Then I should see a confirmation message

  Rule: Birthdate must use YYYY-MM-DD format
    @wip
    Scenario: US9-06 Birthdate with invalid format
      When I signup with birthdate "01-01-2000"
      Then I should see an error message
