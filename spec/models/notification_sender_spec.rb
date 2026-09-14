require 'integration_spec_helper'

describe NotificationSender do
  let(:job_offer) { JobOffer.new(title: 'A title') }

  let(:job_application) do
    JobApplication.create_for(
      'John',
      'Smith',
      '2005-08-09',
      'applicant@test.com',
      job_offer
    )
  end

  it 'delivers the contact info notification' do
    expect(JobVacancy::App)
      .to receive(:deliver)
      .with(:notification, :contact_info_email, job_application)

    described_class.new.call(job_application)
  end
end
