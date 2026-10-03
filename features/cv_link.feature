Feature: CV Link
  In order to see if an applicant is qualified
  As a job offerer
  I want to receive a link to the applicants resume

  Background:
  	Given I am logged in as job offerer
  	Given only a "Web Programmer" offer exists in the offers list

  @wip
  Scenario: US3-01 The postulant's resume is linked on the email
    Given an applicant with email "dario_perez@gmail.com" has attached a resume link "my_cv.pdf"
    When the applicant applies to the "Web Programmer" offer
    Then I get an email with a link to their resume

  Scenario: US3-02 The postulant's resume is not linked
    Given an applicant with email "dario_perez@gmail.com" has not attached a resume link
    When the applicant applies to the "Web Programmer" offer
    Then I get an email without a link to their resume
