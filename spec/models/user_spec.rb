require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

  it "has a valid factory" do
    expect(user).to be_valid
  end

  describe "email validations" do
    it "requires an email address" do
      user.email_address = ""

      expect(user).to be_invalid
      expect(user.errors[:email_address]).to include("can't be blank")
    end

    it "requires the email address to be unique (case insensitive)" do
      create(:user, email_address: "duplicate@example.com")

      user.email_address = "Duplicate@Example.com"

      expect(user).to be_invalid
      expect(user.errors[:email_address]).to include("has already been taken")
    end

    it "requires the email address to have a valid format" do
      user.email_address = "invalid-email"

      expect(user).to be_invalid
      expect(user.errors[:email_address]).to include("is invalid")
    end
  end

  describe "password validations" do
    it "requires passwords to be at least 12 characters" do
      user.password = user.password_confirmation = "short"

      expect(user).to be_invalid
      expect(user.errors[:password]).to include("is too short (minimum is 12 characters)")
    end

    it "requires passwords to be at most 72 characters" do
      long_password = "a" * 73
      user.password = user.password_confirmation = long_password

      expect(user).to be_invalid
      expect(user.errors[:password]).to include("is too long (maximum is 72 characters)")
    end

    it "allows updating without changing the password" do
      existing_user = create(:user)

      existing_user.assign_attributes(email_address: "updated@example.com", password: nil)

      expect(existing_user).to be_valid
    end
  end
end
