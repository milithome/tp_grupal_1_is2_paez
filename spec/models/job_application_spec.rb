require 'spec_helper'

describe JobApplication do
  let(:job_offer) { JobOffer.new(title: 'a title') }
  let(:job_application) do
    described_class.create_for(
      'John',
      'Smith',
      '2005-08-09',
      'applicant@test.com',
      job_offer
    )
  end

  describe 'valid?' do
    it 'should be invalid when name is blank' do
      check_validation(:applicant_name, "Applicant name can't be blank") do
        described_class.create_for(nil, 'Smith', '2005-08-09', 'applicant@test.com', job_offer)
      end
    end

    it 'should be invalid when surname is blank' do
      check_validation(:applicant_surname, "Applicant surname can't be blank") do
        described_class.create_for('John', nil, '2005-08-09', 'applicant@test.com', job_offer)
      end
    end

    it 'should be invalid when birthdate is blank' do
      check_validation(:applicant_birthdate, "Applicant birthdate can't be blank") do
        described_class.create_for('John', 'Smith', nil, 'applicant@test.com', job_offer)
      end
    end

    it 'should be invalid when email is blank' do
      check_validation(:applicant_email, "Applicant email can't be blank") do
        described_class.create_for('John', 'Smith', '2005-08-09', nil, job_offer)
      end
    end

    it 'should be invalid when offer is blank' do
      check_validation(:job_offer, "Job offer can't be blank") do
        described_class.create_for('John', 'Smith', '2005-08-09', 'applicant@test.com', nil)
      end
    end

    it 'should be invalid when email format is invalid' do
      check_validation(:applicant_email, 'Applicant email is invalid') do
        described_class.create_for('John', 'Smith', '2005-08-09', 'invalid-email', job_offer)
      end
    end
  end

  describe 'create_for' do
    it 'should set name' do
      expect(job_application.applicant_name).to eq('John')
    end

    it 'should set surname' do
      expect(job_application.applicant_surname).to eq('Smith')
    end

    it 'should set birthdate' do
      expect(job_application.applicant_birthdate).to eq('2005-08-09')
    end

    it 'should set email' do
      expect(job_application.applicant_email).to eq('applicant@test.com')
    end

    it 'should set job offer' do
      expect(job_application.job_offer).to eq(job_offer)
    end
  end

  describe 'process' do
    it 'should deliver contact info notification' do
      ja = described_class.create_for('John', 'Smith', '2005-08-09', 'applicant@test.com', job_offer)
      expect(JobVacancy::App).to receive(:deliver).with(:notification, :contact_info_email, ja)
      ja.process
    end
  end
end
