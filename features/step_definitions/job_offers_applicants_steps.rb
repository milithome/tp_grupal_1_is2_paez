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
    }
  )

  JobApplicationRepository.new.save(@applicant)
end

When(/^I access my offers$/) do
  visit '/job_offers/my'
end

When(/^I view the applicants to the "(.*?)" offer$/) do |offer_title|
  within('tr', text: offer_title) do
    click_link('Applicants')
  end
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
