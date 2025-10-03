require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'associations' do
    it 'has many sessions' do
      user = create(:user)
      session = create(:session, user: user)
      expect(user.sessions).to include(session)
    end
    
    it 'destroys associated sessions when user is destroyed' do
      user = create(:user)
      create(:session, user: user)
      expect { user.destroy }.to change(Session, :count).by(-1)
    end
  end

  describe 'normalization' do
    it 'normalizes email address by stripping whitespace and downcasing' do
      user = User.new(email_address: '  Test@EXAMPLE.com  ', password: 'password123')
      user.valid?
      expect(user.email_address).to eq('test@example.com')
    end
  end

  describe 'validations' do
    describe 'email_address' do
      it 'validates presence of email_address' do
        user = build(:user, email_address: nil)
        expect(user).not_to be_valid
        expect(user.errors[:email_address]).to include("can't be blank")
      end
      
      it 'validates uniqueness of email_address (case insensitive)' do
        create(:user, email_address: 'test@example.com')
        duplicate_user = build(:user, email_address: 'TEST@EXAMPLE.COM')
        
        expect(duplicate_user).not_to be_valid
        expect(duplicate_user.errors[:email_address]).to include('has already been taken')
      end

      it 'validates format of email_address' do
        valid_emails = %w[
          user@example.com
          USER@example.COM
          user+tag@example.co.uk
          user.name@example.com
          user_name@example-domain.com
        ]
        
        invalid_emails = %w[
          user@
          @example.com
          user.example.com
          user@example
          user@.com
          user@example..com
          user name@example.com
          user@exam ple.com
        ]
        
        valid_emails.each do |email|
          user = build(:user, email_address: email)
          expect(user).to be_valid, "#{email} should be valid"
        end
        
        invalid_emails.each do |email|
          user = build(:user, email_address: email)
          expect(user).not_to be_valid, "#{email} should be invalid"
          expect(user.errors[:email_address]).to include('must be a valid email address')
        end
      end
    end

    describe 'password' do
      context 'on create' do
        it 'requires a password' do
          user = build(:user, password: nil)
          expect(user).not_to be_valid
          expect(user.errors[:password]).to include("can't be blank")
        end

        it 'requires password to be at least 8 characters' do
          user = build(:user, password: 'short')
          expect(user).not_to be_valid
          expect(user.errors[:password]).to include('must be at least 8 characters')
        end

        it 'requires password to be at most 72 characters' do
          user = build(:user, password: 'a' * 73)
          expect(user).not_to be_valid
          expect(user.errors[:password]).to include('must be at most 72 characters')
        end

        it 'accepts valid passwords' do
          valid_passwords = [
            'password',
            'a' * 8,
            'a' * 72,
            'Pass123!@#',
            'very long password with spaces and special chars !@#$%^&*()'
          ]
          
          valid_passwords.each do |password|
            user = build(:user, password: password, password_confirmation: password)
            expect(user).to be_valid, "Password '#{password}' should be valid"
          end
        end
      end

      context 'on update' do
        let(:user) { create(:user) }

        it 'does not validate password if not changed' do
          user.email_address = 'newemail@example.com'
          expect(user).to be_valid
        end

        it 'validates password if changed' do
          user.password = 'short'
          expect(user).not_to be_valid
          expect(user.errors[:password]).to include('must be at least 8 characters')
        end
      end
    end
  end

  describe 'authentication' do
    it 'authenticates with correct password' do
      user = create(:user, password: 'correct_password')
      expect(user.authenticate('correct_password')).to eq(user)
    end

    it 'does not authenticate with incorrect password' do
      user = create(:user, password: 'correct_password')
      expect(user.authenticate('wrong_password')).to be_falsey
    end
  end
end