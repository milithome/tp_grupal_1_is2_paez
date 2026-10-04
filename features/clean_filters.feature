Feature: Clean Filters of offers list 
In order to view the offer list again after having applied filters 
As an applicant
I want to be able to clean the filters

    Background:
        Given that "Web Programmer" and "Web Developer" offer exist in the offers list
        And I access the offers list page

        @wip
        Scenario: US2-01 Clean filters the offer list page
            Given that I have applied "Web Programmer" as a filter
            When I press the button clear
            Then I should see the full list

        @wip
        Scenario: US2-02 Not exist filters in the offer list page
            When I press the button clear
            Then I should see the full list