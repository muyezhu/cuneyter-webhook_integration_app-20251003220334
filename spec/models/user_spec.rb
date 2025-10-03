require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    subject(:user) { build(:user) }

    it 'is valid with valid attributes' do
      expect(user).to be_valid
    end

    describe 'email_address' do
      it 'is invalid without an email address' do
        user.email_address = nil
        expect(user).not_to be_valid
        expect(user.errors[:email_address]).to include("can't be blank")
      end

      it 'is invalid with a duplicate email address' do
        create(:user, email_address: user.email_address)
        expect(user).not_to be_valid
        expect(user.errors[:email_address]).to include('has already been taken')
      end

      it 'is invalid with a malformed email address' do
        user.email_address = 'not-an-email'
        expect(user).not_to be_valid
        expect(user.errors[:email_address]).to include('is invalid')
      end
    end

    describe 'password' do
      it 'is invalid with a password shorter than 8 characters' do
        user.password = 'short'
        user.password_confirmation = 'short'
        expect(user).not_to be_valid
        expect(user.errors[:password]).to include('is too short (minimum is 8 characters)')
      end
    end
  end
end