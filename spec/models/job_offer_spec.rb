require 'spec_helper'

describe JobOffer do
  describe 'valid?' do
    it 'should be invalid when title is blank' do
      check_validation(:title, "Title can't be blank") do
        described_class.new(location: 'a location')
      end
    end

    it 'should be valid when title is not blank' do
      job_offer = described_class.new(title: 'a title')
      expect(job_offer).to be_valid
    end
  end

  describe 'exp_years format' do
    it 'should be valid when field is blank' do
      expect(offer_with_exp_years('')).to be_valid
    end

    %w[0 1 39 40].each do |exp_years|
      it 'should be valid when values are in range' do
        expect(offer_with_exp_years(exp_years)).to be_valid
      end
    end

    ['-1', '41', 'abc', '8.5'].each do |exp_years|
      it 'should be invalid when values are not integers or out of range' do
        expect_invalid_exp_years(exp_years)
      end
    end
  end

  def offer_with_exp_years(exp_years)
    described_class.new(
      title: 'Web Programmer',
      exp_years:
    )
  end

  def expect_invalid_exp_years(exp_years)
    check_validation(
      :exp_years,
      'Exp years must be between 0 and 40'
    ) do
      offer_with_exp_years(exp_years)
    end
  end

  describe '#complete' do
    it 'should default to not completed' do
      job_offer = described_class.new(title: 'Web Programmer')
      expect(job_offer.is_completed).to be false
    end

    it 'should deactivate and complete the offer' do
      job_offer = described_class.new(title: 'Web Programmer', is_active: true, is_completed: false)
      job_offer.complete

      expect(job_offer.is_active).to be false
      expect(job_offer.is_completed).to be true
    end
  end

  describe '#activate' do
    it 'should activate an incomplete offer' do
      job_offer = described_class.new(title: 'Web Programmer', is_active: false, is_completed: false)
      job_offer.activate

      expect(job_offer.is_active).to be true
    end

    it 'should not activate a completed offer' do
      job_offer = described_class.new(title: 'Web Programmer', is_active: false, is_completed: true)
      job_offer.activate

      expect(job_offer.is_active).to be false
    end
  end

  describe '#deactivate' do
    it 'should deactivate an active offer' do
      job_offer = described_class.new(title: 'Web Programmer', is_active: true, is_completed: false)
      job_offer.deactivate

      expect(job_offer.is_active).to be false
    end
  end
end
