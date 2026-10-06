JobVacancy::App.controllers :job_applications do
  get :history do
    if signed_in?
      system = System.new(JobOfferRepository.new, JobApplicationRepository.new, NotificationSender.new,
                          JobVacancy::App.settings.date_provider)
      @postulations = system.applications_for(current_user.email)
      render 'job_applications/history'
    else
      flash[:error] = 'You must be logged in to see your postulations'
      redirect '/login'
    end
  end
end
