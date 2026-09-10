require 'integration_spec_helper'

describe 'JobOffersController' do
  let(:current_user) do
    user = User.new(name: 'Joe', email: 'joe@doe.com', crypted_password: 'secure_pwd')
    UserRepository.new.save(user)
    user
  end

  let(:signed_in_session) { { 'rack.session' => { 'current_user' => current_user.id } } }

  describe 'get :new' do
    it 'should response ok and render job_offers/new' do
      get '/job_offers/new', {}, signed_in_session
      expect(last_response).to be_ok
    end

    it 'should render job_offers/new' do
      expect_any_instance_of(JobVacancy::App).to receive(:render).with('job_offers/new')
      get '/job_offers/new', {}, signed_in_session
    end
  end

  describe 'post :apply' do
    let(:job_offer) { instance_double(JobOffer) }
    let(:job_application) { instance_double(JobApplication, process: nil) }

    let(:application_params) do
      {
        applicant_name: 'John',
        applicant_surname: 'Smith',
        applicant_birthdate: '2005-08-09',
        applicant_email: 'applicant@test.com'
      }
    end

    before(:each) do
      job_offer_repository = instance_double(JobOfferRepository)
      allow(JobOfferRepository).to receive(:new).and_return(job_offer_repository)
      allow(job_offer_repository).to receive(:find)
        .with('1')
        .and_return(job_offer)
    end

    it 'should create an application with applicant information' do
      allow(JobApplication).to receive(:create_for)
        .with('John', 'Smith', '2005-08-09', 'applicant@test.com', job_offer)
        .and_return(job_application)

      post '/job_offers/apply/1', { job_application_form: application_params }, signed_in_session
    end
  end
end
