class System
  MAXIMUM_REM = 10_000
  MINIMUM_REM = 1000

  def initialize(
    job_offer_repository,
    job_application_repository,
    notification_sender,
    date_provider
  )
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
    @notification_sender = notification_sender
    @date_provider = date_provider
  end

  def apply_to_offer(offer_id, application_params)
    job_offer = @job_offer_repository.find(offer_id)

    return { status: :empty_fields, job_offer: } if empty_fields?(application_params)
    return { status: :already_applied, job_offer: } if already_applied?(application_params, job_offer)

    unless valid_remuneration?(application_params[:intended_remuneration])
      return { status: :invalid_remuneration,
               job_offer: }
    end

    save_and_notify(job_offer, application_params)
  rescue ActiveModel::ValidationError => e
    {
      status: :invalid_application,
      error: validation_error_code(e.model.errors),
      job_offer:
    }
  end

  def applicants_for(offer_id, requester)
    job_offer = @job_offer_repository.find(offer_id)

    return { status: :not_owner } unless requester && job_offer.owner.id == requester.id

    {
      status: :success,
      job_offer:,
      applicants: @job_application_repository.find_by_job_offer(job_offer)
    }
  end

  def applications_for(email)
    applications = @job_application_repository.find_by_email(email)
    historial = []
    applications.each do |application|
      historial << HistoryEntry.new(application.job_offer.title, application.applicant_email, application.created_on)
    end
    historial.sort { |a, b| b.date <=> a.date }

    historial
  end

  private

  def valid_remuneration?(remuneration)
    return true if remuneration.nil? || remuneration.empty?

    return false if valid_number?(remuneration)

    return false if (remuneration.to_i < MINIMUM_REM) || (remuneration.to_i > MAXIMUM_REM)

    true
  end

  def valid_number?(remuneration)
    remuneration.to_f.zero? && ((remuneration.to_i >= MINIMUM_REM) || (remuneration.to_i <= MAXIMUM_REM))
  end

  def empty_fields?(application_params)
    required_fields = %i[applicant_email applicant_birthdate applicant_name applicant_surname]
    required_fields.each do |i|
      return true if application_params.value?(i) || application_params[i].to_s.strip.empty?
    end
    false
  end

  def already_applied?(application_params, job_offer)
    @job_application_repository.already_applied?(
      application_params[:applicant_email],
      job_offer
    )
  end

  def save_and_notify(job_offer, application_params)
    application = build_application(job_offer, application_params)
    remuneration = application_params[:intended_remuneration]

    remuneration = MINIMUM_REM.to_s if remuneration.nil? || remuneration.empty?

    return { status: :save_failed, job_offer: } unless @job_application_repository.save(application)

    @notification_sender.call(application, application_params[:cv_link], remuneration)
    @notification_sender.send_cv(application_params[:cv_link], job_offer.owner.email, application, remuneration)

    { status: :success, application: }
  end

  def build_application(job_offer, application_params)
    JobApplication.create_for(
      {
        applicant_name: application_params[:applicant_name],
        applicant_surname: application_params[:applicant_surname],
        applicant_birthdate: application_params[:applicant_birthdate],
        applicant_email: application_params[:applicant_email],
        job_offer:
      },
      current_date: @date_provider.today
    )
  end

  def validation_error_code(errors)
    email_errors = errors.details[:applicant_email]

    return :invalid_email if email_errors.any? { |error| error[:error] == :invalid }
    return :invalid_birthdate if errors[:applicant_birthdate].any?
    return :underage if errors.details[:base].any? do |error|
      error[:error] == :underage
    end

    :invalid_application
  end
end
