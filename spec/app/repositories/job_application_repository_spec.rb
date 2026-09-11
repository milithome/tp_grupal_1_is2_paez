require 'integration_spec_helper'

describe JobApplicationRepository do
  let(:repository) { described_class.new }

  let(:owner) do
    user = User.new(
      name: 'Joe',
      email: 'joe@doe.com',
      crypted_password: 'secure_pwd'
    )
    UserRepository.new.save(user)
    user
  end

  let(:job_offer) do
    offer = JobOffer.new(title: 'Web Programmer', is_active: true)
    offer.owner = owner
    JobOfferRepository.new.save(offer)
    offer
  end

  let(:application) do
    JobApplication.create_for(
      'Juan',
      'Perez',
      '1990-01-15',
      'juan@example.com',
      job_offer
    )
  end

  let(:applicant_attributes) do
    {
      applicant_name: 'Juan',
      applicant_surname: 'Perez',
      applicant_birthdate: '1990-01-15',
      applicant_email: 'juan@example.com'
    }
  end

  describe '#find_by_job_offer' do
    context 'when the offer has applicants' do
      before(:each) { repository.save(application) }

      it 'returns the applicants for the offer' do
        applicant = repository.find_by_job_offer(job_offer).first

        expect(applicant).to have_attributes(applicant_attributes)
      end
    end
  end

  describe '#already_applied?' do
    before(:each) { repository.save(application) }

    it 'returns true when the email already applied to the offer' do
      expect(
        repository.already_applied?('juan@example.com', job_offer)
      ).to be true
    end

    it 'returns false when the email did not apply to the offer' do
      expect(
        repository.already_applied?('other@example.com', job_offer)
      ).to be false
    end

    it 'returns true when the email differs only in letter casing' do
      expect(
        repository.already_applied?('JUAN@EXAMPLE.COM', job_offer)
      ).to be true
    end
  end
end
