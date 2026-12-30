class User < ApplicationRecord
  # Also validates that `password_challenge`, when it is not `nil`, matches
  # the current password (see `Admin::ProfilesController`).
  has_secure_password

  enum :role, {
    super_admin: 0,
    admin: 1,
    publisher: 2,
    moderator: 3
  }, validate: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  encrypts :email_address, deterministic: true

  has_many :sessions, dependent: :destroy

  validates :email_address, presence: true, uniqueness: true
  validates :email_address, format: { with: URI::MailTo::EMAIL_REGEXP }

  with_options if: -> { new_record? || password.present? } do
    validates :password, length: { minimum: 8 }
    validates :password, confirmation: true
    validates :password_confirmation, presence: true
  end

  scope :enabled, -> { where(enabled: true) }

  after_update :destroy_all_sessions, if: -> { saved_change_to_enabled?(to: false) }
  after_update :destroy_other_sessions, if: :saved_change_to_password_digest?

  private

  def destroy_all_sessions
    sessions.destroy_all
  end

  # Keeps the session changing the password, so the user stays logged in.
  def destroy_other_sessions
    sessions.where.not(id: Current.session&.id).destroy_all
  end
end

# == Schema Information
#
# Table name: users
# Database name: primary
#
#  id              :integer          not null, primary key
#  email_address   :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  role            :integer          default("moderator"), not null
#  enabled         :boolean          default(FALSE), not null
#  password_digest :string
#
# Indexes
#
#  index_users_on_email_address  (email_address) UNIQUE
#
