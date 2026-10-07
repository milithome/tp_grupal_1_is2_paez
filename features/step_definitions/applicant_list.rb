Given(/^an applicant has applied to the "(.*?)" offer$/) do |offer_title|
  offer = JobOfferRepository.new.all.find do |job_offer|
    job_offer.title == offer_title
  end

  @applicant = JobApplication.create_for(
    {
      applicant_name: 'John',
      applicant_surname: 'Smith',
      applicant_birthdate: '2005-08-09',
      applicant_email: 'applicant@test.com',
      job_offer: offer
    },
    current_date: Date.new(2025, 1, 15)
  )

  JobApplicationRepository.new.save(@applicant)
end

Given(/^someone applied with the email "([^"]*)"$/) do |email|
  offer = JobOfferRepository.new.all.find do |job_offer|
    job_offer.title == 'Web Programmer'
  end

  applicant = JobApplication.create_for(
    {
      applicant_name: 'John',
      applicant_surname: 'Smith',
      applicant_birthdate: '2000-01-01',
      applicant_email: email,
      job_offer: offer
    },
    current_date: Date.new(2025, 1, 15)
  )

  JobApplicationRepository.new.save(applicant)
  @applicants ||= []
  @applicants << applicant
end

Given(/^a "(.*?)" offer from another user exists in the offers list$/) do |title|
  other_user = User.new(
    name: 'Other offerer',
    email: 'other_offerer@test.com',
    crypted_password: 'secure_pwd'
  )
  UserRepository.new.save(other_user)

  @other_offer = JobOffer.new(
    title:,
    is_active: true
  )
  @other_offer.owner = other_user

  JobOfferRepository.new.save(@other_offer)
end

When(/^I access my offers$/) do
  visit '/job_offers/my'
end

When(/^I view the applicants to the "(.*?)" offer$/) do |offer_title|
  within('tr', text: offer_title) do
    click_link('Applicants')
  end
end

When(/^I access the other offer's list of applicants$/) do
  visit "/job_offers/applicants/#{@other_offer.id}"
end

Then(/^I should see the applicant's details$/) do
  page.should have_content(@applicant.applicant_name)
  page.should have_content(@applicant.applicant_surname)
  page.should have_content(@applicant.applicant_birthdate)
  page.should have_content(@applicant.applicant_email)
end

Then(/^I should be informed that there are no applicants$/) do
  page.should have_content('There are no applicants for this offer.')
end

Then(/^I should be informed that I'm not allowed to view those applicants$/) do
  page.should have_content('You are not allowed to view these applicants')
end

Then(/^I see the applicant with email "([^"]*)" listed$/) do |email|
  page.should have_content(email)
end
