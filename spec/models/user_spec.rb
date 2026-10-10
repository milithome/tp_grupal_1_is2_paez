require 'spec_helper'

describe User do
  subject(:user) { described_class.new({}) }

  describe 'model' do
    it { is_expected.to respond_to(:id) }
    it { is_expected.to respond_to(:name) }
    it { is_expected.to respond_to(:crypted_password) }
    it { is_expected.to respond_to(:email) }
    it { is_expected.to respond_to(:password) }
  end

  describe 'valid?' do
    it 'should be false when name is blank' do
      user = described_class.new(email: 'john.doe@someplace.com',
                                 crypted_password: 'a_secure_passWord!')
      expect(user.valid?).to eq false
      expect(user.errors).to have_key(:name)
    end

    it 'should be false when email is not valid' do
      user = described_class.new(name: 'John Doe', email: 'john',
                                 crypted_password: 'a_secure_passWord!')
      expect(user.valid?).to eq false
      expect(user.errors).to have_key(:email)
    end

    it 'should be false when password is blank' do
      user = described_class.new(name: 'John Doe', email: 'john')
      expect(user.valid?).to eq false
      expect(user.errors).to have_key(:crypted_password)
    end

    it 'should be true when all field are valid' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 crypted_password: 'a_secure_passWord!')
      expect(user.valid?).to eq true
    end

    it 'should be true when password meets requirements' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'Abcd123$')
      expect(user.valid?).to eq true
    end

    it 'should be false when password has less than 8 characters' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'Abcd12$')
      expect(user.valid?).to eq false
      expect(user.errors).to have_key(:password)
    end

    it 'should be false when password has no uppercase letters' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'abcd123$')
      expect(user.valid?).to eq false
      expect(user.errors).to have_key(:password)
    end

    it 'should be false when password has no lowercase letters' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'ABCD123$')
      expect(user.valid?).to eq false
      expect(user.errors).to have_key(:password)
    end

    it 'should be false when password has no numbers' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'Abcdefgh$')
      expect(user.valid?).to eq false
      expect(user.errors).to have_key(:password)
    end

    it 'should be false when password has no valid symbols' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'Abcd1234')
      expect(user.valid?).to eq false
      expect(user.errors).to have_key(:password)
    end

    it 'should be true when password has valid symbols' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'Aa1!"#$%&_-')
      expect(user.valid?).to eq true
    end

    it 'should be false when password has an invalid symbol' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'Abcd123$\\')
      expect(user.valid?).to eq false
      expect(user.errors).to have_key(:password)
    end
  end

  describe 'has password?' do
    let(:password) { 'password' }
    let(:user) do
      described_class.new(password:,
                          email: 'john.doe@someplace.com',
                          name: 'john doe')
    end

    it 'should return false when password do not match' do
      expect(user).not_to have_password('invalid')
    end

    it 'should return true when password do  match' do
      expect(user).to have_password(password)
    end
  end

  describe 'registration with birthdate' do
    it { is_expected.to respond_to(:birthdate) }

    it 'should set birthdate' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'Abcd123$', birthdate: '2007-12-31')
      expect(user.birthdate).to eq '2007-12-31'
    end
  end

  describe 'legal age' do
    let(:current_date) { Date.new(2026, 1, 1) }

    it 'should be invalid when user is under 18 years old' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'Abcd123$', birthdate: '2008-01-02',
                                 current_date:)
      expect(user.valid?).to eq false
      expect(user.errors[:base]).to include('Applicants must be at least 18 years old')
    end
  end

  describe 'maximum age' do
    let(:current_date) { Date.new(2026, 1, 1) }

    it 'should be invalid when user is over 99 years old' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'Abcd123$', birthdate: '1926-12-31',
                                 current_date:)
      expect(user.valid?).to eq false
      expect(user.errors[:base]).to include('Applicants must be at most 99 years old')
    end
  end

  describe 'birthdate format' do
    let(:current_date) { Date.new(2026, 1, 1) }

    xit 'should be invalid when birthdate has invalid format' do
      user = described_class.new(name: 'John Doe', email: 'john@doe.com',
                                 password: 'Abcd123$', birthdate: '01-01-2000',
                                 current_date:)
      expect(user.valid?).to eq false
      expect(user.errors[:birthdate]).to include('must use YYYY-MM-DD format')
    end
  end
end
