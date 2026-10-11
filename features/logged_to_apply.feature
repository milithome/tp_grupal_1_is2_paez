Feature: Logged to apply
  In prevent applications from bots
  As an administrator
  I want applicants to be registered at the time they apply.

  Background:
    Given only a "Web Programmer" offer exists in the offers list
    Given I access the offers list page

  @wip
  Scenario: LA-01 Logged-in user can access the application form
    Given I logged with email "applicant@test.com" and password "Abcd123$"
    When I apply to the offer "Web Programmer"
    Then I access the offer form

  @wip
  Scenario: LA-02  User not logged in cannot access the application form
    Given I am not logged in
    When I apply to the offer "Web Programmer"
    Then I should see an error message
