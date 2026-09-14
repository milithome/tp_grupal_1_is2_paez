class System
  def initialize(job_offer_repository, job_application_repository)
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
  end

  def apply_to_offer(offer_id, application_params)
    job_offer = @job_offer_repository.find(offer_id)

    return { status: :empty_fields, job_offer: } if application_params.values.any? { |value| value.to_s.strip.empty? }

    if @job_application_repository.already_applied?(
      application_params[:applicant_email],
      job_offer
    )
      return { status: :already_applied, job_offer: }
    end

    application = JobApplication.create_for(
      application_params[:applicant_name],
      application_params[:applicant_surname],
      application_params[:applicant_birthdate],
      application_params[:applicant_email],
      job_offer
    )

    return { status: :save_failed, job_offer: } unless @job_application_repository.save(application)

    application.process
    { status: :success, application: }
  end

  def applicants_for(offer_id, requester)
    job_offer = @job_offer_repository.find(offer_id)

    return { status: :not_owner } unless requester && job_offer.owner.id == requester.id

    { status: :sucess, job_offer:, applicants: @job_application_repository.find_by_job_offer(job_offer) }
  end
end
