class FixedDateProvider
  def initialize(date)
    @date = date
  end

  def today
    @date
  end
end
