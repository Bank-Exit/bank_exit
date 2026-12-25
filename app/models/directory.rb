class Directory < ApplicationRecord
  extend Mobility
  include WithCaptcha
  include WithLogoAndBanner
  include WithRating
  include MobilitySearchable

  # Nested records of a proposal, by association. Each delivery zone queries
  # Nominatim, see {GeocodeJob}.
  MAX_NESTED_RECORDS = {
    delivery_zones: 20,
    weblinks: 20
  }.freeze

  attribute :requested_by_user, :boolean, default: false
  attribute :proposition_from, :string

  captcha :nickname

  belongs_to :merchant, optional: true
  has_one :address, as: :addressable, dependent: :destroy
  has_many :coin_wallets, as: :walletable, dependent: :destroy
  has_many :contact_ways, as: :contactable, dependent: :destroy
  # Validated below, only within the limit: each validation queries Nominatim.
  has_many :delivery_zones, as: :deliverable, dependent: :destroy, validate: false
  has_many :weblinks, as: :weblinkable, dependent: :destroy
  has_many :comments, as: :commentable, dependent: :destroy

  # Read-only subsets, meant to be preloaded. Their destruction is
  # already handled by the main associations above.
  with_options dependent: nil do
    has_many :enabled_coin_wallets, -> { enabled },
             as: :walletable, class_name: 'CoinWallet', inverse_of: :walletable
    has_many :enabled_contact_ways, -> { enabled },
             as: :contactable, class_name: 'ContactWay', inverse_of: :contactable
    has_many :enabled_delivery_zones, -> { enabled },
             as: :deliverable, class_name: 'DeliveryZone', inverse_of: :deliverable
    has_many :available_comments, -> { available },
             as: :commentable, class_name: 'Comment', inverse_of: :commentable
  end

  accepts_nested_attributes_for :address, reject_if: :all_blank
  accepts_nested_attributes_for :coin_wallets, allow_destroy: true, reject_if: :all_blank
  accepts_nested_attributes_for :contact_ways, allow_destroy: true
  accepts_nested_attributes_for :delivery_zones, allow_destroy: true
  accepts_nested_attributes_for :weblinks, allow_destroy: true

  translates :name, type: :string
  translates :description, type: :text
  searchable_by name: :string, description: :text

  positioned

  validates :name_en, presence: true
  validates :description_en, presence: true
  validates :category, presence: true, inclusion: { in: :allowed_categories }, if: :requested_by_user?
  validates :category, allow_blank: true, inclusion: { in: :allowed_categories }, unless: :requested_by_user?
  validates :proposition_from, allow_blank: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  MAX_NESTED_RECORDS.each do |association, maximum|
    validates association, length: { maximum: maximum, too_long: :too_many }, if: :requested_by_user?
  end

  validates_associated :coin_wallets
  validates_associated :contact_ways
  validates_associated :delivery_zones, if: -> { errors.exclude?(:delivery_zones) }
  validates_associated :weblinks

  scope :by_position, -> { order(position: :asc) }
  scope :enabled, -> { where(enabled: true) }
  scope :disabled, -> { where(enabled: false) }
  scope :spotlights, -> { where(spotlight: true) }
  scope :by_category, ->(category) { where(category: category) }
  scope :by_coins, lambda { |coins|
    # Handle BTC onchain and Lightning in a similar way
    coins += ['lightning'] if coins.include?('bitcoin')
    joins(:coin_wallets).merge(CoinWallet.enabled).where(coin_wallets: { coin: coins })
  }

  # @return [Hash{String => Integer}] number of directories by category
  def self.top_categories(limit: 3)
    where.not(category: [nil, ''])
         .group(:category)
         .order(count_all: :desc, category: :asc)
         .limit(limit)
         .count
  end

  def allowed_categories
    I18n.t('directories_categories').keys.map(&:to_s)
  end

  def to_param
    [id, slug].join('-')
  end

  def slug
    name.to_s.parameterize
  end
end

# == Schema Information
#
# Table name: directories
# Database name: primary
#
#  id             :integer          not null, primary key
#  category       :string
#  spotlight      :boolean          default(FALSE), not null
#  enabled        :boolean          default(TRUE), not null
#  position       :integer          not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  merchant_id    :integer
#  comments_count :integer          default(0), not null
#
# Indexes
#
#  index_directories_on_category     (category)
#  index_directories_on_merchant_id  (merchant_id)
#  index_directories_on_position     (position) UNIQUE
#
# Foreign Keys
#
#  merchant_id  (merchant_id => merchants.id)
#
