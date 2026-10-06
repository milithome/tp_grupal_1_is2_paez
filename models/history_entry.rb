class HistoryEntry
  attr_reader :title, :email, :date

  def initialize(title, email, date)
    @title = title
    @email = email
    @date = date
  end
end
