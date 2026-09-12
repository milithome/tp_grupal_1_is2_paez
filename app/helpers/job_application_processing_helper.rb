JobVacancy::App.helpers do
  def save_job_application(params, repository)
    @job_application = JobApplication.create_for(
      params[:applicant_name],
      params[:applicant_surname],
      params[:applicant_birthdate],
      params[:applicant_email],
      @job_offer
    )

    repository.save(@job_application)
    @job_application.process
    flash[:success] = 'Contact information sent.'
    redirect '/job_offers'
  end
end
