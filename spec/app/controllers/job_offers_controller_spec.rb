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
    let(:job_offer) { instance_double(JobOffer, id: 1) }
    let(:job_application_repository) do
      instance_double(JobApplicationRepository)
    end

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

      allow(JobApplicationRepository).to receive(:new)
        .and_return(job_application_repository)
      allow(job_application_repository).to receive(:already_applied?)
        .with('applicant@test.com', job_offer)
        .and_return(false)
      allow(job_application_repository).to receive(:save).and_return(true)
    end

    it 'should create an application with applicant information' do
      job_application = instance_double(JobApplication, process: nil)
      allow(JobApplication).to receive(:create_for)
        .with('John', 'Smith', '2005-08-09', 'applicant@test.com', job_offer)
        .and_return(job_application)

      post '/job_offers/apply/1', { job_application_form: application_params }, signed_in_session
    end

    context 'when the candidate already applied to the job offer' do
      before(:each) do
        allow(job_application_repository).to receive(:already_applied?)
          .with('applicant@test.com', job_offer)
          .and_return(true)
      end

      it 'does not create another application and shows an error' do
        expect(JobApplication).not_to receive(:create_for)
        post '/job_offers/apply/1', { job_application_form: application_params }, signed_in_session
        expect(last_response.body).to include('You have already applied for this offer.')
      end
    end
  end
end
