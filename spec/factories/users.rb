# == Schema Information
#
# Table name: users
#
#  id              :integer          not null, primary key
#  email_address   :string           not null
#  password_digest :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#
# Indexes
#
#  index_users_on_email_address  (email_address) UNIQUE
#

FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    password { 'password123' }
    password_confirmation { 'password123' }
    
    trait :with_invalid_email do
      email_address { 'invalid-email' }
    end
    
    trait :with_short_password do
      password { 'short' }
      password_confirmation { 'short' }
    end
    
    trait :with_long_password do
      password { 'a' * 73 }
      password_confirmation { 'a' * 73 }
    end
  end
end
