DEFAULT_EMAIL = 'applicant@test.com'.freeze
DEFAULT_NAME = 'John'.freeze
DEFAULT_SURNAME = 'Smith'.freeze
DEFAULT_BIRTHDATE = '2005-08-09'.freeze

def apply_to_offer(offer_title, email:, name: DEFAULT_NAME,
                   surname: DEFAULT_SURNAME, birthdate: DEFAULT_BIRTHDATE)
  @job_offer = JobOfferRepository.new.all.find do |offer|
    offer.title == offer_title
  end

  raise "Offer '#{offer_title}' does not exist" unless @job_offer

  visit "/job_offers/apply/#{@job_offer.id}"

  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[applicant_name]', with: name)
  fill_in('job_application_form[applicant_surname]', with: surname)
  fill_in('job_application_form[applicant_birthdate]', with: birthdate)
  click_button('Apply')

  @last_email = email
  @applied_offers ||= []
  @applied_offers << @job_offer
end

When(/^I apply with name "([^"]*)", surname "([^"]*)", email "([^"]*)", and birthdate "([^"]*)"$/) do |name, surname, email, birthdate|
  apply_to_offer('Web Programmer', name:, surname:, email:, birthdate:)
end

When(/^I apply with name "([^"]*)"$/) do |name|
  apply_to_offer('Web Programmer', name:, email: DEFAULT_EMAIL)
end

When(/^I apply with surname "([^"]*)"$/) do |surname|
  apply_to_offer('Web Programmer', surname:, email: DEFAULT_EMAIL)
end

When(/^I apply with email "([^"]*)"$/) do |email|
  apply_to_offer('Web Programmer', email:)
end

When(/^I apply with birthdate "([^"]*)"$/) do |birthdate|
  apply_to_offer('Web Programmer', email: DEFAULT_EMAIL, birthdate:)
end

Given(/^I apply to the "([^"]*)" offer with email "([^"]*)"$/) do |offer_title, email|
  apply_to_offer(offer_title, email:)
end

Given(/^a "([^"]*)" offer exists in the offers list$/) do |title|
  offer = JobOffer.new(title:, location: 'a nice job', description: 'a nice job', is_active: true)

  offer.owner = UserRepository.new.first
  JobOfferRepository.new.save(offer)
end

Then(/^I should see a confirmation message$/) do
  page.should have_css('#flashMessage.alert-success')
end

Then(/^I should see an error message$/) do
  page.should have_css('#flashMessage.alert-error')
end

Then(/^I should receive a mail with offerer info$/) do
  email = @last_email || DEFAULT_EMAIL
  mail_path = "#{Padrino.root}/tmp/emails/#{email}"

  File.exist?(mail_path).should be true

  content = File.read(mail_path)
  content.include?(@job_offer.title).should be true
  content.include?(@job_offer.location).should be true
  content.include?(@job_offer.description).should be true
  content.include?(@job_offer.owner.email).should be true
  content.include?(@job_offer.owner.name).should be true
end

Then(/^I should receive two mails with offerer info$/) do
  mail_path = "#{Padrino.root}/tmp/emails/#{@last_email}"

  File.exist?(mail_path).should be true

  content = File.read(mail_path)

  @applied_offers.each do |offer|
    content.include?(offer.title).should be true
    content.include?(offer.owner.email).should be true
  end
end
