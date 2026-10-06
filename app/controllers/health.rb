JobVacancy::App.controllers :health do
  get :index do
    logger.debug 'health'
    UserRepository.new.all
    content_type 'application/json'
    {
      web: 'ok',
      db: 'ok'
    }.to_json
  end

  get :version do
    Version.current
  end

  get :reset do
    JobOfferRepository.new.delete_all
    UserRepository.new.delete_all
  end

  get :date do
    date = Date.parse(params[:date])
    JobVacancy::App.set :date_provider, FixedDateProvider.new(date)
    status 204
  end
end
