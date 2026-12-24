class ContactWay < ApplicationRecord
  enum :role,
       {
         email: 0,
         phone: 1,
         website: 2,
         twitter: 3,
         facebook: 4,
         instagram: 5,
         tiktok: 6,
         youtube: 7,
         odysee: 8,
         crowdbunker: 9,
         francelibretv: 10,
         session: 11,
         signal: 12,
         telegram: 13,
         substack: 14,
         matrix: 15,
         jabber: 16,
         linkedin: 17,
         tripadvisor: 18,
         simplex: 19,
         nostr: 20
       },
       validate: true,
       default: :website

  # Roles suggested first in the proposal forms.
  MAIN_ROLES = %w[website phone email facebook instagram telegram twitter].freeze

  belongs_to :contactable, polymorphic: true

  scope :enabled, -> { where(enabled: true) }

  validates :value, presence: true
  validates :value,
            format: { with: URI::MailTo::EMAIL_REGEXP },
            if: :email?
  validates :value, url: true, if: :website?
  validate :value_must_have_a_safe_scheme, if: :displayed_as_link?

  before_validation :prefix_social_networks, if: :social_network?

  # URL schemes allowed in the links built from the value.
  SAFE_SCHEMES = %w[http https xmpp].freeze

  # Whether the value can be used as a link `href` (e.g. no `javascript:`).
  # A value without scheme (e.g. a handle) is a relative link, so it is safe.
  #
  # @return [Boolean]
  def safe_link?
    # Browsers ignore leading control characters and spaces, and tabs or
    # new lines anywhere, when parsing an URL (e.g. "java\tscript:").
    url = value.to_s.gsub(/[\t\n\r]/, '').sub(/\A[\x00-\x20]+/, '')
    scheme = url[/\A([a-z][a-z\d+.-]*):/i, 1]

    scheme.nil? || scheme.downcase.in?(SAFE_SCHEMES)
  end

  private

  def value_must_have_a_safe_scheme
    errors.add(:value, :invalid_url) unless safe_link?
  end

  # Websites are already checked by {UrlValidator}.
  def displayed_as_link?
    !email? && !phone? && !session? && !signal? && !website?
  end

  def prefix_social_networks
    self.value = SocialUrlPrefixer.call(role, value).presence || value
  end

  # The contact of a SimpleX link is in its fragment, removed by the prefixer.
  def social_network?
    !email? && !website? && !phone? && !substack? && !nostr? && !simplex?
  end
end

# == Schema Information
#
# Table name: contact_ways
# Database name: primary
#
#  id               :integer          not null, primary key
#  role             :integer
#  value            :string
#  enabled          :boolean          default(TRUE), not null
#  contactable_type :string           not null
#  contactable_id   :integer          not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_contact_ways_on_contactable  (contactable_type,contactable_id)
#
