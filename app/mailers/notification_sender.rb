class NotificationSender
  def call(job_application, cv_link, remuneration)
    JobVacancy::App.deliver(
      :notification,
      :contact_info_email,
      job_application,
      cv_link,
      remuneration
    )
  end

  def send_cv(cv_link, offerer_email, job_application, remuneration)
    JobVacancy::App.deliver(
      :notification,
      :cv_link_email,
      cv_link,
      offerer_email,
      job_application,
      remuneration
    )
  end
end
