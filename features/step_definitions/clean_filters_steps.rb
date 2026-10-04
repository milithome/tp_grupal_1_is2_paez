Given(/^that "(.*?)" and "(.*?)" offer exist in the offers list$/) do |job_title1, job_title2|
  @job_title1 = job_title1
  @job_title2 = job_title2
  job_offer_repository = JobOfferRepository.new
  job_offer_repository.delete_all

  owner = UserRepository.new.first

  [job_title1, job_title2].each do |title|
    offer = JobOffer.new(
      title:,
      location: 'a nice job',
      description: 'a nice job'
    )

    offer.owner = owner
    offer.is_active = true

    job_offer_repository.save(offer)
  end
end

Given(/^that I have applied "(.*?)" as a filter$/) do |filter|
  visit '/job_offers'
  fill_in('q', with: filter)
  click_button('search')
end

When(/^I press the button clear$/) do
  click_button('clear')
end

Then(/^I should see the full list$/) do
  page.should have_content(@job_title1)
  page.should have_content(@job_title2)
end
