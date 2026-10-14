class JobOffer
  include ActiveModel::Validations

  attr_accessor :id, :user, :user_id, :title,
                :location, :description, :is_active,
                :is_completed, :exp_years,
                :updated_on, :created_on

  validates :title, presence: true
  validate :exp_years_is_valid

  def initialize(data = {})
    @id = data[:id]
    @title = data[:title]
    @location = data[:location]
    @exp_years = data[:exp_years]
    @description = data[:description]
    @is_active = data[:is_active]
    @is_completed = data.fetch(:is_completed, false)
    @updated_on = data[:updated_on]
    @created_on = data[:created_on]
    @user_id = data[:user_id]
    validate!
  end

  def owner
    user
  end

  def owner=(a_user)
    self.user = a_user
  end

  def activate
    self.is_active = true unless is_completed
  end

  def deactivate
    self.is_active = false
  end

  def complete
    self.is_active = false
    self.is_completed = true
  end

  def old_offer?
    (Date.today - updated_on) >= 30
  end

  private

  def exp_years_is_valid
    @exp_years = 0 if exp_years.to_s.strip.empty?

    experience = Integer(exp_years, exception: false)

    return if experience&.between?(0, 40)

    errors.add(:exp_years, 'must be between 0 and 40')
  end
end
