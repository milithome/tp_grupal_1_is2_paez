APPLICANT_PASSWORD = 'Passw0rd!'.freeze
APPLICANT_NAME = 'Applicant'.freeze
HISTORY_LINK = 'My postulations'.freeze
NO_POSTULATIONS_MESSAGE = 'You have not applied to any offer yet.'.freeze

DEFAULT_SURNAME = 'Smith'.freeze
DEFAULT_BIRTHDATE = '2005-08-09'.freeze

def create_user_with_email(email)
  user = User.new(name: APPLICANT_NAME, email:, password: APPLICANT_PASSWORD)
  UserRepository.new.save(user)
  user
end

Given(/^I am logged in with my email "([^"]*)"$/) do |email|
  create_user_with_email(email) unless UserRepository.new.find_by_email(email)
  @applicant_email = email

  visit '/login'
  fill_in('user[email]', with: email)
  fill_in('user[password]', with: APPLICANT_PASSWORD)
  click_button('Login')

  page.should have_content(email)
end

When(/^I access the postulation history$/) do
  click_link(HISTORY_LINK)
end

Then(/^I should see message telling me I have not applied$/) do
  page.should have_content(NO_POSTULATIONS_MESSAGE)
end

Then('I should see my postulation for {string} with date {string}') do |string, string2|
  page.should have_content(string)
  page.should have_content(string2)
end

Given('I applied to {string} on {string} with mail {string}') do |string, string2, string3|
  within('tr', string) do
    click_link('Apply')
  end

  fill_in('job_application_form[applicant_email]', with: string3)
  fill_in('job_application_form[applicant_name]', with: APPLICANT_NAME)
  fill_in('job_application_form[applicant_surname]', with: DEFAULT_SURNAME)
  fill_in('job_application_form[applicant_birthdate]', with: DEFAULT_BIRTHDATE)

  page.driver.post('/date', string2)
  click_button('Apply')
end

# TODO: Get array from this two and then compare position indexes
Then('I should see my postulation for {string} as the 1st postulation in the history') do |_string|
  pending # Write code here that turns the phrase above into concrete actions
end

Then('I should see my postulation for {string} as the 2nd postulation in the history') do |_string|
  pending # Write code here that turns the phrase above into concrete actions
end
