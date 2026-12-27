class APIToken < ApplicationRecord
  has_secure_token :token
  encrypts :token, deterministic: true

  validates :name, presence: true
  validates :token, presence: true, uniqueness: true

  scope :enabled, -> { where(enabled: true) }
  scope :disabled, -> { where(enabled: false) }
  scope :expired, -> { where(expired_at: ...Time.current) }
  scope :unexpired, -> { where(expired_at: [nil, Time.current..]) }

  # @return [Symbol]
  def status
    return :disabled unless enabled?
    return :expired if expired?

    :enabled
  end

  def live?
    enabled? && available?
  end

  def available?
    !expired?
  end

  def expired?
    return false unless expired_at

    expired_at < Time.current
  end
end

# == Schema Information
#
# Table name: api_tokens
# Database name: primary
#
#  id             :integer          not null, primary key
#  name           :string
#  description    :text
#  token          :string           not null
#  requests_count :integer          default(0), not null
#  enabled        :boolean          default(FALSE), not null
#  expired_at     :datetime
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
# Indexes
#
#  index_api_tokens_on_token  (token) UNIQUE
#
