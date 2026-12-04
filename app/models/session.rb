class Session < ApplicationRecord
  # The user must log in again after this duration.
  DURATION = 30.days

  belongs_to :user

  scope :active, -> { where(created_at: DURATION.ago..) }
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
