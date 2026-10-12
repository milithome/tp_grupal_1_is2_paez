Feature: Required Experience
In order to receive qualified applicants on an offer
As a job offerer
I want to specify the required years of experience

Background:
  Given I am logged in as job offerer
  And I access the new offer page

Rule: Validate experience numeric range when provided
    Scenario: US7-01 Create offer without indicating experience
        When I create a 'Web Programmer' offer without indicating experience
        Then I should see a offer created confirmation message

    Scenario Outline: US7-02 Create offer with valid experience
        When I create a 'Web Programmer' offer with '<years>' years of experience required
        Then I should see a offer created confirmation message

        Examples:
            | years |
            | 0     |
            | 1     |
            | 39    |
            | 40    |

    Scenario Outline: US7-03 Reject offer with invalid experience
        When I create a 'Web Programmer' offer with '<years>' years of experience required
        Then I should see an error message

        Examples:
            | years |
            | -1    |
            | 41    |
            | abc   |
            | 8.5   |

Rule: Display experience requirement on offer pages
    Scenario: US7-04 Show experience in job offer list
        Given I create a 'Backend Developer' offer with '5' years of experience required
        And I activate the offer
        When I access the offers list page
        Then I should see the offer with '5 years' as the year requirement

    @wip
    Scenario: US7-05 Show experience in owner's offers list
        Given I create a 'Backend Developer' offer with '5' years of experience required
        And I activate the offer
        When I access my offers
        Then I should see the offer with '5 years' as the year requirement

    @wip
    Scenario: US7-06 Show 0 years of experience as None in lists
        Given I create a 'Frontend Developer' offer with '0' years of experience required
        And I activate the offer
        When I access the offers list page
        Then I should see the offer with 'None' as the year requirement

    @wip
    Scenario: US7-07 Show no experience as None in lists
        Given I create a 'Frontend Developer' offer without indicating experience
        And I activate the offer
        When I access the offers list page
        Then I should see the offer with 'None' as the year requirement

    @wip
    Scenario: US7-08 Show 1 year of experience as singular in lists
        Given I create a 'Frontend Developer' offer with '1' year of experience required
        And I activate the offer
        When I access the offers list page
        Then I should see the offer with '1 year' as the year requirement
