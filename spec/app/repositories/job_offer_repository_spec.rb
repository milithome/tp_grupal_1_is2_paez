require 'integration_spec_helper'

describe JobOfferRepository do
  let(:repository) { described_class.new }

  let(:owner) do
    user = User.new(name: 'Joe', email: 'joe@doe.com', crypted_password: 'secure_pwd')
    UserRepository.new.save(user)
    user
  end

  describe 'deactive_old_offers' do
    let!(:today_offer) do
      today_offer = JobOffer.new(title: 'a title',
                                 updated_on: Date.today,
                                 is_active: true,
                                 user_id: owner.id)
      repository.save(today_offer)
      today_offer
    end

    let!(:thirty_day_offer) do
      thirty_day_offer = JobOffer.new(title: 'a title',
                                      updated_on: Date.today - 45,
                                      is_active: true,
                                      user_id: owner.id)
      repository.save(thirty_day_offer)
      thirty_day_offer
    end

    it 'should deactivate offers updated 45 days ago' do
      repository.deactivate_old_offers

      updated_offer = repository.find(thirty_day_offer.id)
      expect(updated_offer.is_active).to eq false
    end

    it 'should not deactivate offers created today' do
      repository.deactivate_old_offers

      not_updated_offer = repository.find(today_offer.id)
      expect(not_updated_offer.is_active).to eq true
    end
  end

  describe '#save' do
    it 'preserves the experience years' do
      offer = offer_with_experience
      repository.save(offer)
      persisted_offer = repository.find(offer.id)
      expect(persisted_offer.exp_years).to eq offer.exp_years
    end

    it 'defaults to not completed when saved' do
      offer = offer_with_experience
      repository.save(offer)

      persisted_offer = repository.find(offer.id)
      expect(persisted_offer.is_completed).to be false
    end

    it 'preserves the completed state' do
      offer = offer_with_experience
      offer.complete
      repository.save(offer)
      expect(repository.find(offer.id).is_completed).to be true
      expect(repository.find(offer.id).is_active).to be false
    end
  end

  def offer_with_experience
    JobOffer.new(
      title: 'Backend Developer',
      exp_years: 5,
      is_active: true,
      user_id: owner.id
    )
  end
end
