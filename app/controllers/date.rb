JobVacancy::App.controllers :date do
  post :index, map: '/date' do
    date = Date.parse(params[:date])
    JobVacancy::App.set :date_provider, FixedDateProvider.new(date)
    status 204
  end
end
