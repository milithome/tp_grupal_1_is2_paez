SIGNUP_NAME = 'User'.freeze
SIGNUP_EMAIL = 'user@test.com'.freeze
SIGNUP_PASSWORD = 'Abcd123$'.freeze

When(/^I signup with birthdate "([^"]*)"$/) do |birthdate|
  fill_in('user[name]', with: SIGNUP_NAME)
  fill_in('user[email]', with: SIGNUP_EMAIL)
  fill_in('user[password]', with: SIGNUP_PASSWORD)
  fill_in('user[password_confirmation]', with: SIGNUP_PASSWORD)
  fill_in('user[birthdate]', with: birthdate)
  click_button('Create')
end
