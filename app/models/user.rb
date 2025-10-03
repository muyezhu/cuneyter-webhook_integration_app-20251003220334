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

class User < ApplicationRecord
  has_secure_password
  has_many :sessions, inverse_of: :user, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  # Email validations
  validates :email_address, presence: true,
                           uniqueness: { case_sensitive: false },
                           format: { 
                             with: URI::MailTo::EMAIL_REGEXP,
                             message: "must be a valid email address"
                           }
  
  # Password validations
  # BCrypt has a maximum password length of 72 bytes
  validates :password, length: { 
    minimum: 8, 
    maximum: 72,
    too_short: "must be at least %{count} characters",
    too_long: "must be at most %{count} characters"
  }, if: :password_digest_changed?
end
