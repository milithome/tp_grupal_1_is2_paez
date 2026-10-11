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
      {
        applicant_name: 'Juan',
        applicant_surname: 'Perez',
        applicant_birthdate: '1990-01-15',
        applicant_email: 'juan@example.com',
        job_offer:
      },
      current_date: Date.new(2025, 1, 15)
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
    context 'when an applicant already applied' do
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

    context 'when an applicant email is stored in uppercase' do
      before(:each) do
        uppercase_email_application = JobApplication.create_for(
          {
            applicant_name: 'Jose',
            applicant_surname: 'Smith',
            applicant_birthdate: '1990-01-15',
            applicant_email: 'JOSE@EXAMPLE.COM',
            job_offer:
          },
          current_date: Date.new(2025, 1, 15)
        )
        repository.save(uppercase_email_application)
      end

      it 'returns true when the received email is lowercase' do
        expect(
          repository.already_applied?('jose@example.com', job_offer)
        ).to be true
      end
    end
  end

  describe '#find_by_email' do
    context 'when the applicant has no postulations' do
      it 'returns an empty collection' do
        expect(repository.find_by_email('juan@example.com')).to be_empty
      end
    end

    context 'when the applicant has postulations' do
      before(:each) { repository.save(application) }

      it 'returns the postulations for the applicant' do
        postulation = repository.find_by_email('juan@example.com').first

        expect(postulation).to have_attributes(applicant_attributes)
      end
    end

    context 'when the email differs only in letter casing' do
      before(:each) { repository.save(application) }

      it 'finds the postulations' do
        expect(repository.find_by_email('JUAN@EXAMPLE.COM')).not_to be_empty
      end
    end
  end

  describe '#save' do
    it 'preserves the application timestamps' do
      repository.save(application)
      persisted_application = repository.find(application.id)
      expect(persisted_application.created_on).to eq(application.created_on)
      expect(persisted_application.updated_on).to eq(application.updated_on)
    end
  end

  def second_application
    JobApplication.create_for(
      applicant_attributes.merge(applicant_name: 'Maria',
                                 applicant_surname: 'Lopez',
                                 applicant_email: 'maria@example.com',
                                 job_offer:),
      current_date: Date.new(2025, 1, 15)
    )
  end

  describe '#delete' do
    it 'deletes all applications for the specified offer' do
      repository.save(application)
      repository.save(second_application)

      repository.destroy_by_job_offer(job_offer)

      expect(repository.find_by_job_offer(job_offer)).to be_empty
    end
  end
end
