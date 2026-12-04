class Session < ApplicationRecord
  # The user must log in again after this duration.
  DURATION = 30.days

  belongs_to :user

  scope :active, -> { where(created_at: DURATION.ago..) }

  # Finds the session stored in the cookie, if it can still be used.
  #
  # @param id [Integer, nil]
  # @return [Session] if it is active and its user is enabled
  # @return [nil] otherwise
  def self.resume(id)
    return if id.blank?

    active.joins(:user).merge(User.enabled).find_by(id: id)
  end
end

# == Schema Information
#
# Table name: sessions
# Database name: primary
#
#  id         :integer          not null, primary key
#  user_id    :integer          not null
#  ip_address :string
#  user_agent :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_sessions_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
