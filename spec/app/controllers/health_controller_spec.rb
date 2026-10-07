require 'spec_helper'

describe 'HealthController' do
  it 'should include version' do
    get '/health/version'
    expect(last_response.body.include?(Version.current)).to eq(true)
  end

  xit 'restores the real date provider when date is actual' do
    get '/health/date', date: '2026-01-01'
    get '/health/date', date: 'actual'
    expect(JobVacancy::App.settings.date_provider).to be_a(RealDateProvider)
  end

  xit 'sets a fixed date provider' do
    get '/health/date', date: '2026-01-01'
    expect(JobVacancy::App.settings.date_provider.today).to eq(Date.new(2026, 1, 1))
  end
end
