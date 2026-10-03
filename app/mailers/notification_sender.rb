class NotificationSender
  def call(job_application, cv_link)
    JobVacancy::App.deliver(
      :notification,
      :contact_info_email,
      job_application,
      cv_link
    )
  end

  def send_cv(cv_link, offerer_email, job_application)
    JobVacancy::App.deliver(
      :notification,
      :cv_link_email,
      cv_link,
      offerer_email,
      job_application
    )
  end
end
