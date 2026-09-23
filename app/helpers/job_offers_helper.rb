# Helper methods defined here can be accessed in any controller or view in the application

JobVacancy::App.helpers do
  def job_offer_params
    params[:job_offer_form].to_h.symbolize_keys
  end

  def job_application_params
    params[:job_application_form].to_h.symbolize_keys
  end

  def render_job_application_error(message)
    @job_application = JobApplicationForm.new
    flash.now[:error] = message
    render 'job_offers/apply'
  end
end
