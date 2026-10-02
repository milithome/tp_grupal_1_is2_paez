class NotificationSender
  def call(job_application)
    JobVacancy::App.deliver(
      :notification,
      :contact_info_email,
      job_application
    )
  end

  def send_cv(cv_link, offerer_email)
    JobVacancy::App.deliver(
      :notification,
      :cv_link_email,
      cv_link,
      offerer_email
    )
  end
end
