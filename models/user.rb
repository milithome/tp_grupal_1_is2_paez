class User
  include ActiveModel::Validations

  attr_accessor :id, :name, :email, :birthdate, :password, :crypted_password, :updated_on, :created_on, :current_date

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i

  VALID_PASSWORD_REGEX = /\A(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[!"#$%&_-])[A-Za-z\d!"#$%&_-]{8,}\z/

  ISO_DATE_REGEX = /\A\d{4}-\d{2}-\d{2}\z/

  LEGAL_AGE = 18

  MAX_AGE = 99

  MONTHS = 12

  validates :name, :crypted_password, presence: true
  validates :email, presence: true, format: { with: VALID_EMAIL_REGEX,
                                              message: 'invalid' }
  validate :adult?
  validate :maximum_age?
  validate :birthdate_format?
  validates :password, format: { with: VALID_PASSWORD_REGEX, message: 'doesn\'t meet requirements' }, allow_nil: true

  def initialize(data = {})
    @id = data[:id]
    @name = data[:name]
    @email = data[:email]
    @birthdate = data[:birthdate]
    @current_date = data[:current_date]
    @password = data[:password]
    @crypted_password = if data[:password].nil?
                          data[:crypted_password]
                        else
                          Crypto.encrypt(data[:password])
                        end
    @updated_on = data[:updated_on]
    @created_on = data[:created_on]
  end

  def has_password?(password)
    Crypto.decrypt(crypted_password) == password
  end

  def adult?
    return unless current_date && birthdate

    parsed = parsed_birthdate
    return unless parsed

    if parsed > (current_date << (LEGAL_AGE * MONTHS))
      errors.add(:base, :underage,
                 message: "Applicants must be at least #{LEGAL_AGE} years old")
    end
  end

  def maximum_age?
    return unless current_date && birthdate

    parsed = parsed_birthdate
    return unless parsed

    if parsed < (current_date << (MAX_AGE * MONTHS))
      errors.add(:base, :too_old,
                 message: "Applicants must be at most #{MAX_AGE} years old")
    end
  end

  def birthdate_format?
    return if birthdate.nil? || birthdate.strip.empty?
    return if parsed_birthdate

    errors.add(:birthdate, 'must use YYYY-MM-DD format')
  end

  private

  def parsed_birthdate
    return unless birthdate&.match?(ISO_DATE_REGEX)  # o el regex inline por ahora

    Date.iso8601(birthdate)
  rescue Date::Error
    nil
  end
end
