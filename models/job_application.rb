class JobApplication
  include ActiveModel::Validations

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i
  ISO_DATE_REGEX = /\A\d{4}-\d{2}-\d{2}\z/

  LEGAL_AGE = 18
  MONTHS = 12

  attr_accessor :id, :applicant_name, :applicant_surname,
                :applicant_birthdate, :applicant_email, :job_offer,
                :created_on, :updated_on, :current_date

  validates :applicant_name, :applicant_surname,
            :applicant_birthdate, :applicant_email,
            :job_offer, presence: true

  validates :applicant_email,
            format: { with: VALID_EMAIL_REGEX },
            allow_blank: true

  validate :birthdate_format?
  validate :adult?

  def birthdate_format?
    return if applicant_birthdate.nil? || applicant_birthdate.strip.empty?
    return if parsed_birthdate

    errors.add(:applicant_birthdate, 'must use YYYY-MM-DD format')
  end

  def adult?
    return unless current_date

    birthdate = parsed_birthdate
    return unless birthdate

    if birthdate > (current_date << (LEGAL_AGE * MONTHS))
      errors.add(:base, :underage, message: "Applicants must be at least #{LEGAL_AGE} years old")
    end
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

  def self.create_for(data, current_date:)
    new(data.merge(
          current_date:,
          created_on: current_date,
          updated_on: current_date
        ))
  end

  private

  def parsed_birthdate
    return if applicant_birthdate.nil? || applicant_birthdate.strip.empty?
    return unless applicant_birthdate.match?(ISO_DATE_REGEX)

    Date.iso8601(applicant_birthdate)
  rescue Date::Error
    nil
  end
end
