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
    @job_offer = JobOfferForm.from(JobOfferRepository.new.find(params[:offer_id]))
    @job_application = JobApplicationForm.new
    # TODO: validate the current user is the owner of the offer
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

    case result[:status]
    when :success
      flash[:success] = 'Contact information sent.'
      redirect '/job_offers'
    when :already_applied
      @job_offer = result[:job_offer]
      render_job_application_error('You have already applied for this offer.')
    when :save_failed
      @job_offer = result[:job_offer]
      render_job_application_error('Could not save the application.')
    when :empty_fields
      @job_offer = result[:job_offer]
      render_job_application_error('Empty fields are not allowed.')
    when :invalid_application
      @job_offer = result[:job_offer]
      if result[:errors][:applicant_email].include?('is invalid')
        render_job_application_error('The email entered is invalid.')
      else
        render_job_application_error(result[:errors].full_messages.first)
      end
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
    if JobOfferRepository.new.destroy(@job_offer)
      flash[:success] = 'Offer deleted'
    else
      flash.now[:error] = 'Title is mandatory'
    end
    redirect 'job_offers/my'
  end
end
