Given(/^I access the new offer page$/) do
  visit '/job_offers/new'
end

When(/^I create a '(.*?)' offer without indicating experience$/) do |offer_title|
  fill_in('job_offer_form[title]', with: offer_title)
  fill_in('job_offer_form[location]', with: 'Buenos Aires')
  fill_in('job_offer_form[description]', with: 'Remote')
  click_button('Create')

  @title = JobOfferRepository.new.all.find do |offer|
    offer.title == offer_title
  end
end

When('I create a {string} offer with {string} year(s) of experience required') do |offer_title, exp_years|
  fill_in('job_offer_form[title]', with: offer_title)
  fill_in('job_offer_form[location]', with: 'Buenos Aires')
  fill_in('job_offer_form[exp_years]', with: exp_years)
  fill_in('job_offer_form[description]', with: 'Remote')
  click_button('Create')

  @title = JobOfferRepository.new.all.find do |offer|
    offer.title == offer_title
  end
end

Then(/^I should see the offer with '(.*?)' as the year requirement$/) do |requirement|
  rows = all('tr:has(td)')

  expect(rows[0]).to have_css('td:nth-child(1)', text: @title)
  expect(rows[0]).to have_css('td:nth-child(3)', text: requirement)
end
