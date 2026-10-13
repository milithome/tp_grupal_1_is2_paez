require 'integration_spec_helper'

describe System do
  let(:job_offer_repository) { instance_double(JobOfferRepository) }
  let(:job_application_repository) { instance_double(JobApplicationRepository) }
  let(:notification_sender) { instance_double(NotificationSender) }
  let(:date_provider) { instance_double(FixedDateProvider, today: Date.new(2026, 9, 15)) }

  let(:job_offer) do
    JobOffer.new(title: 'Web Programmer').tap do |offer|
      offer.owner = owner
    end
  end

  describe '#apply_to_offer' do
    before(:each) do
      allow(job_offer_repository).to receive(:find).with(10).and_return(job_offer)
      allow(job_application_repository).to receive(:already_applied?).and_return(false)
    end

    it 'saves the application and sends a notification' do
      allow(job_application_repository).to receive(:save).and_return(true)

      expect(notification_sender).to receive(:call)

      expect(notification_sender).to receive(:send_cv)

      expect(apply_to_offer).to include(status: :success)
    end

    it 'returns empty_fields when fields are blank' do
      expect(job_application_repository).not_to receive(:already_applied?)

      expect(apply_to_offer(valid_params.merge(applicant_name: ' ')))
        .to include(status: :empty_fields)
    end

    it 'does not save an application that already exists' do
      allow(job_application_repository).to receive(:already_applied?).and_return(true)
      expect(job_application_repository).not_to receive(:save)

      expect(apply_to_offer).to include(status: :already_applied)
    end

    it 'returns invalid_email for an invalid email' do
      params = valid_params.merge(applicant_email: 'invalid-email')

      expect(apply_to_offer(params))
        .to include(status: :invalid_application, error: :invalid_email)
    end

    it 'returns underage for an underage applicant' do
      params = valid_params.merge(applicant_birthdate: '2010-01-01')

      expect(apply_to_offer(params))
        .to include(status: :invalid_application, error: :underage)
    end

    it 'does not notify when saving fails' do
      allow(job_application_repository).to receive(:save).and_return(false)
      expect(notification_sender).not_to receive(:call)

      expect(apply_to_offer).to include(status: :save_failed)
    end
  end

  describe '#applicants_for' do
    before(:each) do
      allow(job_offer_repository).to receive(:find).with(10).and_return(job_offer)
    end

    it 'returns the applicants when the requester owns the offer' do
      expect(applicants_for_owner).to include(status: :success, job_offer:, applicants:)
    end

    it 'returns not_owner when the requester does not own the offer' do
      requester = instance_double(User, id: 2)

      expect(job_application_repository).not_to receive(:find_by_job_offer)

      expect(system.applicants_for(10, requester)).to include(status: :not_owner)
    end

    it 'returns not owner when the requester is nil' do
      expect(system.applicants_for(10, nil)).to include(status: :not_owner)
    end
  end

  describe '#cv_link' do
    before(:each) do
      valid_application
    end

    it 'applies successfully to the offer and triggers the notification sender' do
      expect(notification_sender).to receive(:call)
      expect(notification_sender).to receive(:send_cv)

      expect(apply_to_offer).to include(status: :success)
    end
  end

  describe 'Application history' do
    it 'is empty when no application has been made' do
      allow(job_application_repository).to receive(:find_by_email).and_return([])
      expect(system.applications_for('Offerer@test.com').empty?).to eq true
    end

    it 'has one offer which was previously applied on' do
      allow(job_application_repository).to receive(:find_by_email)
        .and_return([create_application('Title1',
                                        current_date: Date.new(2026, 5, 5))])
      applications = system.applications_for('applicant@test.com')
      assert_history_entry(applications[0], 'Title1', 'applicant@test.com', Date.new(2026, 5, 5).to_date)
    end

    it 'returns the offers sorted from latest to oldest' do
      allow_multiple_history_entrys_on_double
      applications = system.applications_for('applicant@test.com')
      assert_history_entry(applications[1], 'Title2', 'applicant@test.com', Date.new(2026, 5, 6).to_date)
      assert_history_entry(applications[0], 'Title1', 'applicant@test.com', Date.new(2026, 5, 5).to_date)
    end
  end

  describe 'Remuneration in application' do
    before(:each) do
      valid_application
    end

    it 'returns error when intended remuneration fails when remuneration is negative' do
      application_params = valid_params_with_rem('-1000')

      expect(apply_to_offer(application_params)).to include(status: :invalid_remuneration)
    end

    it 'returns error when intended remuneration is less than 1000' do
      application_params = valid_params_with_rem('999')
      expect(apply_to_offer(application_params)).to include(status: :invalid_remuneration)
    end

    it 'returns error when intended remuneration is greater than 10000' do
      application_params = valid_params_with_rem('10001')
      expect(apply_to_offer(application_params)).to include(status: :invalid_remuneration)
    end

    it 'returns error when intended remuneration is not a number' do
      application_params = valid_params_with_rem('@')
      expect(apply_to_offer(application_params)).to include(status: :invalid_remuneration)
    end

    it 'sends the application email with remuneration' do
      application_params = valid_params_with_rem('5000')
      job_application = stub_application_creation
      expect(notification_sender).to receive(:call).with(job_application, nil, '5000')
      expect(notification_sender).to receive(:send_cv).with(nil, 'Offerer@test.com', job_application, '5000')
      expect(apply_to_offer(application_params)).to include(status: :success)
    end

    it 'sends the application email with default remuneration' do
      application_params = valid_params_with_rem(nil)
      job_application = stub_application_creation
      expect(notification_sender).to receive(:call).with(job_application, nil, '1000')
      expect(notification_sender).to receive(:send_cv).with(nil, 'Offerer@test.com', job_application, '1000')
      expect(apply_to_offer(application_params)).to include(status: :success)
    end

    it 'sends the application email with default remuneration when input is empty string' do
      application_params = valid_params_with_rem('')
      job_application = stub_application_creation
      expect(notification_sender).to receive(:call).with(job_application, nil, '1000')
      expect(notification_sender).to receive(:send_cv).with(nil, 'Offerer@test.com', job_application, '1000')
      expect(apply_to_offer(application_params)).to include(status: :success)
    end
  end

  def allow_multiple_history_entrys_on_double
    allow(job_application_repository).to receive(:find_by_email)
      .and_return([create_application('Title1', current_date: Date.new(2026, 5, 5)),
                   create_application('Title2', current_date: Date.new(2026, 5, 6))])
  end

  def assert_history_entry(entry, title, email, date)
    expect(entry.title).to eq title
    expect(entry.email).to eq email
    expect(entry.date.to_date).to eq date.to_date
  end

  def valid_application
    allow(job_offer_repository).to receive(:find).with(10).and_return(job_offer)
    allow(job_application_repository).to receive(:already_applied?).and_return(false)
    allow(job_application_repository).to receive(:save).and_return(true)
  end

  def owner
    instance_double(User, id: 1, email: 'Offerer@test.com')
  end

  def stub_application_creation
    job_application = instance_double(JobApplication)

    allow(JobApplication).to receive(:create_for)
      .with(
        {
          applicant_name: 'John',
          applicant_surname: 'Smith',
          applicant_birthdate: '2005-08-09',
          applicant_email: 'applicant@test.com',
          job_offer:
        },
        current_date: date_provider.today
      )
      .and_return(job_application)

    job_application
  end

  def create_application(offer_title, current_date: nil)
    values = {
      applicant_name: 'John',
      applicant_surname: 'Smith',
      applicant_birthdate: '2005-08-09',
      applicant_email: 'applicant@test.com',
      job_offer: JobOffer.new(title: offer_title)
    }

    application = JobApplication.create_for(values, current_date:)
    application.created_on = current_date
    application
  end

  def valid_params
    {
      applicant_name: 'John',
      applicant_surname: 'Smith',
      applicant_birthdate: '2005-08-09',
      applicant_email: 'applicant@test.com'
    }
  end

  def valid_params_with_rem(remuneration)
    {
      applicant_name: 'John',
      applicant_surname: 'Smith',
      applicant_birthdate: '2005-08-09',
      applicant_email: 'applicant@test.com',
      intended_remuneration: remuneration
    }
  end

  def system
    described_class.new(
      job_offer_repository,
      job_application_repository,
      notification_sender,
      date_provider
    )
  end

  def apply_to_offer(params = valid_params)
    system.apply_to_offer(10, params)
  end

  def applicants
    ['first applicant']
  end

  def applicants_for_owner
    allow(job_application_repository)
      .to receive(:find_by_job_offer)
      .with(job_offer)
      .and_return(applicants)
    system.applicants_for(10, owner)
  end
end
