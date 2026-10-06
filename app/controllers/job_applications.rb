JobVacancy::App.controllers :job_applications do
  get :history do
    if signed_in?
      @postulations = JobApplicationRepository.new.find_by_email(current_user.email)
      render 'job_applications/history'
    else
      flash[:error] = 'You must be logged in to see your postulations'
      redirect '/login'
    end
  end
end
