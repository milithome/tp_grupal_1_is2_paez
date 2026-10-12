Given('I submit to the offer with email {string}') do |string|
  create_user_with_email(string)
  visit('/login')
  fill_in('user[email]', with: string)
  fill_in('user[password]', with: APPLICANT_PASSWORD)
  click_button('Login')

  visit('/job_offers')
  click_link 'Apply'
  fill_in('job_application_form[applicant_email]', with: string)
  fill_in('job_application_form[applicant_name]', with: 'John')
  fill_in('job_application_form[applicant_surname]', with: 'Smith')
  fill_in('job_application_form[applicant_birthdate]', with: '2005-08-09')
end

When('I do not specify my intended remuneration') do
  # Nothing happens!
end

Then('the intended remuneration is {string}') do |string|
  check_remuneration_on_email('applicant@test.com', string)
end

When('My intended remuneration is {string}') do |string|
  fill_in('job_application_form[intended_remuneration]', with: string)
end

Then('The application is succesful') do
  page.should have_css('#flashMessage.alert-success')
end

When('I apply to the offer') do
  click_button('Apply')
end

Then('the offerer receives an email with {string} as my intended remuneration') do |string|
  check_remuneration_on_email('offerer@test.com', string)
end

Then('I get an email with {string} as my intended remuneration') do |string|
  check_remuneration_on_email('applicant@test.com', string)
end

def check_remuneration_on_email(email, remuneration)
  mail_path = "#{Padrino.root}/tmp/emails/#{email}"
  File.exist?(mail_path).should be true
  content = File.read(mail_path)
  content.include?(remuneration).should be true
end
