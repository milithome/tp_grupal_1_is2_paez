Given(/^I logged with email "(.*?)" and password "(.*?)"$/) do |email, password|
  user = User.new(name: 'Applicant',
                  email:,
                  password:)

  UserRepository.new.save(user)

  visit '/login'
  fill_in('user[email]', with: email)
  fill_in('user[password]', with: password)
  click_button('Login')

  visit '/job_offers'
end

When(/^I apply to the offer "(.*?)"$/) do |offer_title|
  @job_offer = JobOfferRepository.new.all.find do |job_offer|
    job_offer.title == offer_title
  end

  within('tr', text: offer_title) do
    click_link('Apply')
  end
end

Then(/^I access the offer form$/) do
  current_path.should eq("/job_offers/apply/#{@job_offer.id}")
end

Given(/^I am not logged in$/) do
end
