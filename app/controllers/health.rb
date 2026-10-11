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

  get :date do
    halt 401, 'Not allowed' if ENV['TESTING_FEATURES'] == 'disabled'

    if params[:date] == 'actual'
      JobVacancy::App.set :date_provider, RealDateProvider.new
    else
      JobVacancy::App.set :date_provider, FixedDateProvider.new(Date.parse(params[:date]))
    end
    status 204
  end

  get :reset do
    JobOfferRepository.new.delete_all
    UserRepository.new.delete_all
    JobVacancy::App.set :date_provider, RealDateProvider.new
  end
end
