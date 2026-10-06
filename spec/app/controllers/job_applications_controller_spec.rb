require 'integration_spec_helper'

describe 'JobApplicationsController' do
  let(:current_user) do
    user = User.new(name: 'Joe', email: 'joe@doe.com', crypted_password: 'secure_pwd')
    UserRepository.new.save(user)
    user
  end

  let(:signed_in_session) { { 'rack.session' => { 'current_user' => current_user.id } } }

  describe 'get :history' do
    xit 'should response ok' do
      get '/job_applications/history', {}, signed_in_session

      expect(last_response).to be_ok
    end

    xit 'should render job_applications/history' do
      expect_any_instance_of(JobVacancy::App).to receive(:render).with('job_applications/history')

      get '/job_applications/history', {}, signed_in_session
    end

    xit 'tells the applicant they have not applied to any offer' do
      get '/job_applications/history', {}, signed_in_session

      expect(last_response.body).to include('You have not applied to any offer yet.')
    end

    context 'when there is no logged in user' do
      xit 'redirects to the login page' do
        get '/job_applications/history'

        expect(last_response).to be_redirect
        expect(last_response.location).to end_with('/login')
      end
    end
  end
end
