class JobOfferForm
  attr_accessor :id, :title, :location, :exp_years, :description

  def self.from(a_job_offer)
    form = JobOfferForm.new
    form.id = a_job_offer.id
    form.title = a_job_offer.title
    form.location = a_job_offer.location
    form.exp_years = a_job_offer.exp_years
    form.description = a_job_offer.description
    form
  end
end
