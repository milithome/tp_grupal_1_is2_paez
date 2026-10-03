class User
  include ActiveModel::Validations

  attr_accessor :id, :name, :email, :password, :crypted_password, :updated_on, :created_on

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i

  MINIMUM_LEN = 8
  VALID_PASSWORD_REGEX = /\A(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[!"#$%&_-])[A-Za-z\d!"#$%&_-]+\z/

  validates :name, :crypted_password, presence: true
  validates :email, presence: true, format: { with: VALID_EMAIL_REGEX,
                                              message: 'invalid' }
  validates :password, length: { minimum: MINIMUM_LEN }, allow_nil: true
  validates :password, format: { with: VALID_PASSWORD_REGEX, message: 'doesn\'t meet requirements' }, allow_nil: true

  def initialize(data = {})
    @id = data[:id]
    @name = data[:name]
    @email = data[:email]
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
end
