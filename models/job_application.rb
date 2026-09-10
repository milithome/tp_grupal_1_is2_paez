class JobApplication
  include ActiveModel::Validations

  attr_accessor :applicant_name, :applicant_surname, :applicant_birthdate, :applicant_email, :job_offer

  validates :applicant_name, :applicant_surname, :applicant_birthdate, :applicant_email, :job_offer, presence: true

  def initialize(name, surname, birthdate, email, offer)
    @applicant_name = name
    @applicant_surname = surname
    @applicant_birthdate = birthdate
    @applicant_email = email
    @job_offer = offer
    validate!
  end

  def self.create_for(name, surname, birthdate, email, offer)
    JobApplication.new(name, surname, birthdate, email, offer)
  end

  def process
    JobVacancy::App.deliver(:notification, :contact_info_email, self)
  end
end
