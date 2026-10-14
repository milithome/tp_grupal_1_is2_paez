APPLICATION_ERROR_MESSAGES = {
  already_applied: 'You have already applied for this offer.',
  save_failed: 'Could not save the application.',
  empty_fields: 'Empty fields are not allowed.',
  invalid_email: 'The email entered is invalid.',
  invalid_birthdate: 'Date of birth must use YYYY-MM-DD format.',
  underage: 'Applicants must be at least 18 years old.',
  invalid_application: 'Could not process the application.',
  invalid_remuneration: 'Intended remuneration must be between 1000 and 10000 USD.'
}.freeze

JobVacancy::App.controllers :job_offers do
  get :my do
    @offers = JobOfferRepository.new.find_by_owner(current_user)
    render 'job_offers/my_offers'
  end

  get :index do
    @offers = JobOfferRepository.new.all_active
    render 'job_offers/list'
  end

  get :new do
    @job_offer = JobOfferForm.new
    render 'job_offers/new'
  end

  get :latest do
    @offers = JobOfferRepository.new.all_active
    render 'job_offers/list'
  end

  get :edit, with: :offer_id do
    @job_offer = JobOfferForm.from(JobOfferRepository.new.find(params[:offer_id]))
    # TODO: validate the current user is the owner of the offer
    render 'job_offers/edit'
  end

  get :complete, with: :offer_id do
    @job_offer = JobOfferForm.from(JobOfferRepository.new.find(params[:offer_id]))
    render 'job_offers/complete'
  end

  get :applicants, with: :offer_id do
    system = System.new(JobOfferRepository.new, JobApplicationRepository.new, NotificationSender.new,
                        JobVacancy::App.settings.date_provider)

    requester = signed_in? ? current_user : nil
    result = system.applicants_for(params[:offer_id], requester)

    if result[:status] == :not_owner
      flash[:error] = 'You are not allowed to view these applicants'
      redirect 'job_offers/my'
    else
      @job_offer = result[:job_offer]
      @applicants = result[:applicants]
      render 'job_offers/applicants'
    end
  end

  get :apply, with: :offer_id do
    unless signed_in?
      flash[:error] = 'You need to be logged in to apply for an offer'
      redirect '/job_offers'
    end
    @job_offer = JobOfferForm.from(JobOfferRepository.new.find(params[:offer_id]))
    @job_application = JobApplicationForm.new

    render 'job_offers/apply'
  end

  post :search do
    @offers = JobOfferRepository.new.search_by_title(params[:q])
    render 'job_offers/list'
  end

  post :apply, with: :offer_id do
    system = System.new(JobOfferRepository.new, JobApplicationRepository.new, NotificationSender.new,
                        JobVacancy::App.settings.date_provider)

    result = system.apply_to_offer(params[:offer_id], job_application_params)

    if result[:status] == :success
      flash[:success] = 'Contact information sent'
      redirect '/job_offers'
    else
      @job_offer = result[:job_offer]
      error_code = result[:error] || result[:status]
      render_job_application_error(APPLICATION_ERROR_MESSAGES.fetch(error_code))
    end
  end

  post :create do
    job_offer = JobOffer.new(job_offer_params)
    job_offer.owner = current_user
    if JobOfferRepository.new.save(job_offer)
      flash[:success] = 'Offer created'
      redirect '/job_offers/my'
    end
  rescue ActiveModel::ValidationError => e
    @job_offer = JobOfferForm.new
    @errors = e.model.errors
    flash.now[:error] = 'Please review the errors'
    render 'job_offers/new'
  end

  post :update, with: :offer_id do
    @job_offer = JobOffer.new(job_offer_params.merge(id: params[:offer_id]))
    @job_offer.owner = current_user

    if JobOfferRepository.new.save(@job_offer)
      flash[:success] = 'Offer updated'
      redirect '/job_offers/my'
    end
  rescue ActiveModel::ValidationError => e
    @job_offer = JobOfferForm.new
    @errors = e.model.errors
    flash.now[:error] = 'Please review the errors'
    render 'job_offers/edit'
  end

  put :complete, with: :offer_id do
    repository = JobOfferRepository.new
    @job_offer = repository.find(params[:offer_id])
    @job_offer.complete

    if repository.save(@job_offer)
      flash[:success] = "Offer '#{@job_offer.title}' marked as completed"
    else
      flash[:error] = 'Operation failed'
    end

    redirect '/job_offers/my'
  end

  put :activate, with: :offer_id do
    @job_offer = JobOfferRepository.new.find(params[:offer_id])
    @job_offer.activate
    if JobOfferRepository.new.save(@job_offer)
      flash[:success] = 'Offer activated'
    else
      flash.now[:error] = 'Operation failed'
    end

    redirect '/job_offers/my'
  end

  delete :destroy do
    @job_offer = JobOfferRepository.new.find(params[:offer_id])
    JobApplicationRepository.new.destroy_by_job_offer(@job_offer)
    if JobOfferRepository.new.destroy(@job_offer)
      flash[:success] = 'Offer deleted'
    else
      flash.now[:error] = 'Title is mandatory'
    end
    redirect 'job_offers/my'
  end
end
