require 'spec_helper'

describe JobApplication do
  let(:job_offer) { JobOffer.new(title: 'a title') }
  let(:job_application) { create_application }

  def create_application(current_date: nil, **attributes)
    values = {
      applicant_name: 'John',
      applicant_surname: 'Smith',
      applicant_birthdate: '2005-08-09',
      applicant_email: 'applicant@test.com',
      job_offer:
    }.merge(attributes)

    described_class.create_for(values, current_date:)
  end

  describe 'valid?' do
    it 'should be invalid when name is blank' do
      check_validation(:applicant_name, "Applicant name can't be blank") do
        create_application(applicant_name: nil)
      end
    end

    it 'should be invalid when surname is blank' do
      check_validation(:applicant_surname, "Applicant surname can't be blank") do
        create_application(applicant_surname: nil)
      end
    end

    it 'should be invalid when birthdate is blank' do
      check_validation(:applicant_birthdate, "Applicant birthdate can't be blank") do
        create_application(applicant_birthdate: nil)
      end
    end

    it 'should be invalid when email is blank' do
      check_validation(:applicant_email, "Applicant email can't be blank") do
        create_application(applicant_email: nil)
      end
    end

    it 'should be invalid when offer is blank' do
      check_validation(:job_offer, "Job offer can't be blank") do
        create_application(job_offer: nil)
      end
    end

    it 'should be invalid when email format is invalid' do
      check_validation(:applicant_email, 'Applicant email is invalid') do
        create_application(applicant_email: 'invalid-email')
      end
    end
  end

  describe 'age validation' do
    def underage_application
      create_application(
        applicant_birthdate: '2008-08-09',
        current_date: Date.new(2026, 8, 8)
      )
    end

    def adult_application
      create_application(
        applicant_birthdate: '2008-08-09',
        current_date: Date.new(2026, 8, 9)
      )
    end

    it 'should be invalid when applicant is under 18 years old' do
      check_validation(:base, 'Applicants must be at least 18 years old') do
        underage_application
      end
    end

    it 'should be valid when applicant is exactly 18 years old' do
      expect(adult_application).to be_a(described_class)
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

    it 'should set current_date' do
      date = Date.new(2026, 8, 8)
      application = create_application(current_date: date)
      expect(application.current_date).to eq(date)
    end

    it 'requires a current date' do
      attributes = { applicant_name: 'John', applicant_surname: 'Smith', applicant_birthdate: '2005-08-09',
                     applicant_email: 'applicant@test.com', job_offer: }
      expect { described_class.create_for(attributes) }.to raise_error(ArgumentError)
    end

    it 'should set the current date as created_on and updated_on' do
      date = Date.new(2026, 8, 8)
      application = create_application(current_date: date)
      expect(application.created_on).to eq(date)
      expect(application.updated_on).to eq(date)
    end
  end
end
