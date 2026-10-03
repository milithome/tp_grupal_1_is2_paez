Given(/^I access the signup page$/) do
  visit '/register'
end

When(/^I signup with password "(.*)"$/) do |password|
  fill_in('user[name]', with: 'User')
  fill_in('user[email]', with: 'user@test.com')
  fill_in('user[password]', with: password)
  fill_in('user[password_confirmation]', with: password)
  click_button('Create')
end
