class JobApplication
  include ActiveModel::Validations

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i

  attr_accessor :id, :applicant_name, :applicant_surname,
                :applicant_birthdate, :applicant_email, :job_offer,
                :created_on, :updated_on, :current_date

  validates :applicant_name, :applicant_surname,
            :applicant_birthdate, :applicant_email,
            :job_offer, presence: true

  validates :applicant_email,
            format: { with: VALID_EMAIL_REGEX },
            allow_blank: true

  validate :adult?

  def adult?
    return if applicant_birthdate.nil? || applicant_birthdate.strip.empty?
    return if current_date.nil?

    birthdate = Date.parse(applicant_birthdate)

    errors.add(:base, 'Applicants must be at least 18 years old') if
      birthdate > (current_date << (18 * 12))
  end

  def initialize(data = {})
    @id = data[:id]
    @applicant_name = data[:applicant_name]
    @applicant_surname = data[:applicant_surname]
    @applicant_birthdate = data[:applicant_birthdate]
    @applicant_email = data[:applicant_email]
    @job_offer = data[:job_offer]
    @created_on = data[:created_on]
    @updated_on = data[:updated_on]
    @current_date = data[:current_date]

    validate!
  end

  def self.create_for(data, current_date: nil)
    new(data.merge(current_date:))
  end
end
