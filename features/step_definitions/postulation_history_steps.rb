APPLICANT_PASSWORD = 'Passw0rd!'.freeze
APPLICANT_NAME = 'Applicant'.freeze
HISTORY_LINK = 'My postulations'.freeze
NO_POSTULATIONS_MESSAGE = 'You have not applied to any offer yet.'.freeze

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
