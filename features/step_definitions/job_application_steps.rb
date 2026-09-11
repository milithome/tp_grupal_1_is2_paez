require 'date'

Given(/^only a "(.*?)" offer exists in the offers list$/) do |job_title|
  JobOfferRepository.new.delete_all
  @job_offer = JobOffer.new(title: job_title, location: 'a nice job', description: 'a nice job')
  @job_offer.owner = UserRepository.new.first
  @job_offer.is_active = true

  JobOfferRepository.new.save @job_offer
end

Given(/^I access the offers list page$/) do
  visit '/job_offers'
end

When(/^I apply$/) do
  click_link 'Apply'
  fill_in('job_application_form[applicant_email]', with: 'applicant@test.com')
  fill_in('job_application_form[applicant_name]', with: 'John')
  fill_in('job_application_form[applicant_surname]', with: 'Smith')
  fill_in('job_application_form[applicant_birthdate]', with: '2005-08-09')
  click_button('Apply')
end

When(/^I apply with email "(.*?)"$/) do |email|
  click_link 'Apply'
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[applicant_name]', with: 'John')
  fill_in('job_application_form[applicant_surname]', with: 'Smith')
  fill_in('job_application_form[applicant_birthdate]', with: '2005-08-09')
  click_button('Apply')
end

When(/^I apply for the same job offer with email "(.*?)"$/) do |email|
  click_link 'Apply'
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[applicant_name]', with: 'John')
  fill_in('job_application_form[applicant_surname]', with: 'Smith')
  fill_in('job_application_form[applicant_birthdate]', with: '2005-08-09')
  click_button('Apply')
end

When(/^I apply with a birthdate corresponding to 17 years old$/) do
  birthdate = (Date.today << (17 * 12)).strftime('%Y-%m-%d')

  click_link 'Apply'
  fill_in('job_application_form[applicant_email]', with: 'applicant@test.com')
  fill_in('job_application_form[applicant_name]', with: 'John')
  fill_in('job_application_form[applicant_surname]', with: 'Smith')
  fill_in('job_application_form[applicant_birthdate]', with: birthdate)
  click_button('Apply')
end

When(/^I apply with a birthdate corresponding to 18 years old$/) do
  birthdate = (Date.today << (18 * 12)).strftime('%Y-%m-%d')

  click_link 'Apply'
  fill_in('job_application_form[applicant_email]', with: 'applicant@test.com')
  fill_in('job_application_form[applicant_name]', with: 'John')
  fill_in('job_application_form[applicant_surname]', with: 'Smith')
  fill_in('job_application_form[applicant_birthdate]', with: birthdate)
  click_button('Apply')
end

Then(/^I should receive a mail with offerer info$/) do
  mail_store = "#{Padrino.root}/tmp/emails"
  file = File.open("#{mail_store}/applicant@test.com", 'r')
  content = file.read
  content.include?(@job_offer.title).should be true
  content.include?(@job_offer.location).should be true
  content.include?(@job_offer.description).should be true
  content.include?(@job_offer.owner.email).should be true
  content.include?(@job_offer.owner.name).should be true
end

Then(/^I should be informed that I have already applied for this offer$/) do
  page.should have_content('You have already applied for this offer.')
end

Then(/^I should be informed email is not valid$/) do
  page.should have_content('The email entered is invalid.')
end

Then(/^I should be informed that applicants must be at least 18 years old$/) do
  page.should have_content(
    'Applicants must be at least 18 years old'
  )
end
