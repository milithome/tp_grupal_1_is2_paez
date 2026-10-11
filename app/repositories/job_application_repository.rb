class JobApplicationRepository < BaseRepository
  self.table_name = :job_applications
  self.model_class = 'JobApplication'

  def find_by_job_offer(job_offer)
    load_collection(dataset.where(job_offer_id: job_offer.id))
  end

  def find_by_email(email)
    load_collection(
      dataset
        .where(Sequel.function(:lower, :applicant_email) => email.downcase)
        .order(Sequel.desc(:created_on), Sequel.asc(:id))
    )
  end

  def already_applied?(email, job_offer)
    dataset.where(
      job_offer_id: job_offer.id
    ).where(
      Sequel.function(:lower, :applicant_email) => email.downcase
    ).any?
  end

  def destroy_by_job_offer(job_offer)
    dataset.where(job_offer_id: job_offer.id).delete
  end

  protected

  def load_object(record)
    job_offer = JobOfferRepository.new.find(record[:job_offer_id])

    JobApplication.new(
      id: record[:id],
      applicant_name: record[:applicant_name],
      applicant_surname: record[:applicant_surname],
      applicant_birthdate: record[:applicant_birthdate],
      applicant_email: record[:applicant_email],
      job_offer:,
      created_on: record[:created_on],
      updated_on: record[:updated_on]
    )
  end

  def changeset(job_application)
    {
      applicant_name: job_application.applicant_name,
      applicant_surname: job_application.applicant_surname,
      applicant_birthdate: job_application.applicant_birthdate,
      applicant_email: job_application.applicant_email,
      job_offer_id: job_application.job_offer.id
    }
  end
end
