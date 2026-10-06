JobVacancy::App.controllers :job_applications do
  get :history do
    render 'job_applications/history'
  end
end
