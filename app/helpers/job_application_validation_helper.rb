JobVacancy::App.helpers do
  def empty_application_fields?(params)
    params.values.any? { |value| value.to_s.strip.empty? }
  end

  def render_validation_error(error)
    if error.model.errors[:applicant_email].include?('is invalid')
      render_job_application_error('The email entered is invalid.')
    else
      render_job_application_error(error.model.errors.full_messages.first)
    end
  end
end
