JobVacancy::App.controllers :job_applications do
  get :history do
    @postulations = JobApplicationRepository.new.find_by_email(current_user.email)
    render 'job_applications/history'
  end
end
