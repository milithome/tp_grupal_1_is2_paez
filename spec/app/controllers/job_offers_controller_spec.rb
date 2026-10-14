require 'integration_spec_helper'

describe 'JobOffersController' do
  let(:signed_in_session) do
    user = User.new(
      name: 'Joe',
      email: 'joe@doe.com',
      crypted_password: 'secure_pwd'
    )
    UserRepository.new.save(user)
    { 'rack.session' => { 'current_user' => user.id } }
  end

  def session_for(user)
    { 'rack.session' => { 'current_user' => user.id } }
  end

  def stored_offer
    JobOfferRepository.new.find(offer.id)
  end

  describe 'get :new' do
    it 'should response ok and render job_offers/new' do
      get '/job_offers/new', {}, signed_in_session

      expect(last_response).to be_ok
    end

    it 'should render job_offers/new' do
      expect_any_instance_of(JobVacancy::App)
        .to receive(:render)
        .with('job_offers/new')

      get '/job_offers/new', {}, signed_in_session
    end
  end

  describe 'post :apply' do
    let(:offerer_owner) { instance_double(User, email: 'Offerer@test.com') }
    let(:job_offer) do
      instance_double(JobOffer, id: 1, owner: offerer_owner)
    end

    let(:job_application_repository) do
      instance_double(JobApplicationRepository)
    end

    let(:notification_sender) do
      instance_double(NotificationSender)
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

      allow(NotificationSender).to receive(:new).and_return(notification_sender)
    end

    it 'creates an application and sends a notification' do
      job_application = stub_application_creation

      expect(notification_sender).to receive(:call).with(job_application, nil, '1000')

      expect(notification_sender).to receive(:send_cv).with(nil, 'Offerer@test.com', job_application, '1000')

      submit_application
    end

    context 'when the candidate already applied to the job offer' do
      before(:each) do
        allow(job_application_repository).to receive(:already_applied?)
          .with('applicant@test.com', job_offer)
          .and_return(true)
      end

      it 'does not create another application, notify, and shows an error' do
        expect(JobApplication).not_to receive(:create_for)
        expect(notification_sender).not_to receive(:call)

        submit_application

        expect(last_response.body)
          .to include('You have already applied for this offer.')
      end
    end

    def application_params
      {
        applicant_name: 'John',
        applicant_surname: 'Smith',
        applicant_birthdate: '2005-08-09',
        applicant_email: 'applicant@test.com',
        intended_remuneration: nil
      }
    end

    def submit_application
      post '/job_offers/apply/1',
           { job_application_form: application_params },
           signed_in_session
    end

    def stub_application_creation
      job_application = instance_double(JobApplication)

      allow(JobApplication).to receive(:create_for)
        .with(
          {
            applicant_name: 'John',
            applicant_surname: 'Smith',
            applicant_birthdate: '2005-08-09',
            applicant_email: 'applicant@test.com',
            job_offer:
          },
          current_date: JobVacancy::App.settings.date_provider.today
        )
        .and_return(job_application)

      job_application
    end
  end

  describe 'offer state changes' do
    let(:owner) do
      User.new(name: 'Owner', email: 'owner@test.com', crypted_password: 'pwd')
          .tap { |user| UserRepository.new.save(user) }
    end

    let(:intruder) do
      User.new(name: 'Intruder', email: 'intruder@test.com', crypted_password: 'pwd')
          .tap { |user| UserRepository.new.save(user) }
    end

    let(:offer) do
      JobOffer.new(title: 'Web Programmer', is_active: true).tap do |job_offer|
        job_offer.owner = owner
        JobOfferRepository.new.save(job_offer)
      end
    end

    describe 'put :complete' do
      xit 'it does not complete the offer if it is not the owner' do
        put "/job_offers/complete/#{offer.id}", {}, session_for(intruder)

        expect(last_response.location).to end_with('/job_offers/my')
        expect(stored_offer.is_completed).to eq false
      end

      xit 'redirects to login if it is not logged' do
        put "/job_offers/complete/#{offer.id}"

        expect(last_response.location).to end_with('/login')
        expect(stored_offer.is_completed).to eq false
      end

      xit 'it does complete the offer if it is the owner' do
        put "/job_offers/complete/#{offer.id}", {}, session_for(owner)
        expect(stored_offer.is_completed).to eq true
      end
    end

    def application_params
      {
        applicant_name: 'John',
        applicant_surname: 'Smith',
        applicant_birthdate: '2005-08-09',
        applicant_email: 'applicant@test.com',
        intended_remuneration: nil
      }
    end

    def submit_application
      post '/job_offers/apply/1',
           { job_application_form: application_params },
           signed_in_session
    end

    def stub_application_creation
      job_application = instance_double(JobApplication)

      allow(JobApplication).to receive(:create_for)
        .with(
          {
            applicant_name: 'John',
            applicant_surname: 'Smith',
            applicant_birthdate: '2005-08-09',
            applicant_email: 'applicant@test.com',
            job_offer:
          },
          current_date: JobVacancy::App.settings.date_provider.today
        )
        .and_return(job_application)

      job_application
    end
  end
end
