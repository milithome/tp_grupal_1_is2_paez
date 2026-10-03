OFFERER_EMAIL = 'offerer@test.com'.freeze

def fill_data(email)
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[applicant_name]', with: DEFAULT_NAME)
  fill_in('job_application_form[applicant_surname]', with: DEFAULT_SURNAME)
  fill_in('job_application_form[applicant_birthdate]', with: DEFAULT_BIRTHDATE)
end

Given('an applicant with email {string} has attached a resume link {string}') do |string, string2|
  @job_offer = JobOfferRepository.new.all.find do |offer|
    offer.title == 'Web Programmer'
  end
  visit "/job_offers/apply/#{@job_offer.id}"
  fill_data(string)
  fill_in('job_application_form[cv_link]', with: string2)
end

When('the applicant applies to the {string} offer') do |_|
  click_button('Apply')
end

Then('I get an email with a link to their resume') do
  offerer_mail_path = "#{Padrino.root}/tmp/emails/#{OFFERER_EMAIL}"
  File.exist?(offerer_mail_path).should be true
  content = File.read(offerer_mail_path)
  content.include?('my_cv.pdf').should be true

  email = @last_email || DEFAULT_EMAIL
  applicant_mail_path = "#{Padrino.root}/tmp/emails/#{email}"
  File.exist?(applicant_mail_path).should be true

  content = File.read(applicant_mail_path)
  content.include?('my_cv.pdf').should be true
end

Given('an applicant with email {string} has not attached a resume link') do |string|
  @job_offer = JobOfferRepository.new.all.find do |offer|
    offer.title == 'Web Programmer'
  end
  visit "/job_offers/apply/#{@job_offer.id}"
  fill_data(string)
end

Then('I get an email without a link to their resume') do
  offerer_mail_path = "#{Padrino.root}/tmp/emails/#{OFFERER_EMAIL}"
  File.exist?(offerer_mail_path).should be true

  email = @last_email || DEFAULT_EMAIL
  applicant_mail_path = "#{Padrino.root}/tmp/emails/#{email}"
  File.exist?(applicant_mail_path).should be true
end
