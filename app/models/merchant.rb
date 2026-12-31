class Merchant < ApplicationRecord
  extend Mobility

  include Deletable
  include Sluggable
  include WithLogoAndBanner
  include WithRating

  has_one :directory, dependent: :nullify
  has_many :comments, as: :commentable, dependent: :destroy
  # Read-only subset of `comments`, which already handles their destruction.
  has_many :available_comments, -> { available },
           as: :commentable, class_name: 'Comment',
           inverse_of: :commentable, dependent: nil

  # The name and description are localized through Mobility (backend :column):
  # one `<attribute>_<locale>` column per locale, filled with the matching OSM
  # `<attribute>:<locale>` key only. Columns without their own key stay nil
  # and fall back on the English column at read time (I18n fallbacks); the
  # English column also holds the default texts, resolved at synchronization
  # time by {Merchants::FeatureMapper}.
  translates :name, :description, backend: :column

  # Columns searched by `by_query`, besides the name and description columns
  # of the current locale.
  SEARCHABLE_COLUMNS = %i[full_address category].freeze
  WAY_IDENTIFIER_SUFFIX = '~'.freeze

  RECENTLY_ADDED_PERIOD = 14.days
  COUNTRY_PAGE_MIN_MERCHANTS = 3

  # Social networks stored in `contact_<network>` columns, in display order.
  SOCIAL_NETWORKS = %i[
    session signal matrix jabber telegram
    facebook instagram twitter youtube odysee
    crowdbunker francelibretv tiktok linkedin
    tripadvisor nostr
  ].freeze

  # Details expected on a merchant, with the columns which can hold them.
  DETAILS = {
    'opening_hours' => %i[opening_hours],
    'website' => %i[website],
    'contact' => [:phone, :email, *SOCIAL_NETWORKS.map { :"contact_#{it}" }],
    'address' => %i[full_address]
  }.freeze

  scope :by_query, lambda { |query|
    # A blank query matches every merchant (e.g. `/search` without params).
    pattern = "%#{sanitize_sql_like(query.to_s)}%"

    # The name and description live in one column per locale: the columns of
    # the current locale are searched, plus the English ones when different,
    # as English texts are displayed as fallback.
    columns = [*SEARCHABLE_COLUMNS]
    %i[name description].each do |attribute|
      columns << :"#{attribute}_#{I18n.locale}"
      columns << :"#{attribute}_en" unless I18n.locale == I18n.default_locale
    end

    columns
      .map { |column| where(arel_table[column].matches(pattern, '\\')) }
      .reduce(where(identifier: query), :or)
  }

  scope :by_category, ->(category) { where(category: category) }
  scope :by_country, ->(country) { where(country: country) }
  scope :by_continent, ->(continent) { where(continent_code: continent) }
  # Implicit receivers only in these scopes: an explicit `Merchant.`
  # receiver would lose the conditions of the relation they are chained on.
  scope :bitcoin_onchain, -> { where(bitcoin: true) }
  scope :lightning, -> { where(lightning: true).or(where(contact_less: true)) }
  scope :bitcoin, -> { bitcoin_onchain.or(lightning) }
  scope :monero, -> { where(monero: true) }
  scope :june, -> { where(june: true) }
  scope :without_monero_or_june, -> { where(monero: false, june: false) }
  scope :onchain_only, -> { bitcoin_onchain.or(monero).or(june) }
  scope :silver, -> { where(silver: true) }
  scope :gold, -> { where(gold: true) }

  scope :in_france, -> { by_country('FR') }
  scope :no_kyc, -> { where(ask_kyc: false) }
  scope :not_atms, -> { where.not(category: :atm).or(where(category: nil)) }
  scope :recently_added, -> { where(created_at: RECENTLY_ADDED_PERIOD.ago..) }
  scope :missing_detail, ->(detail) { where(DETAILS.fetch(detail).index_with([nil, ''])) }

  # A blank time zone, e.g. cleared by an admin, is detected again.
  normalizes :time_zone, with: -> { it.presence }

  validates :time_zone, inclusion: { in: ->(_merchant) { TZInfo::Timezone.all_identifiers } }, allow_nil: true

  # The synchronization upserts the merchants without these callbacks: it
  # assigns the same columns in dedicated steps.
  before_save :assign_opening_slots, if: :opening_hours_changed?
  before_save :assign_time_zone, if: -> { time_zone.nil? }

  # Condition matching the merchants of a time zone open at a minute of the
  # week, see {OpeningHours::Slots}.
  OPEN_IN_TIME_ZONE_SQL = <<~SQL.squish.freeze
    (merchants.time_zone = :time_zone AND EXISTS (
      SELECT 1 FROM json_each(merchants.opening_slots) AS slot
      WHERE json_extract(slot.value, '$[0]') <= :minute
        AND json_extract(slot.value, '$[1]') > :minute
    ))
  SQL

  # Age of the last survey from which a merchant is considered
  # outdated, see `#outdated_level`.
  MEDIUM_OUTDATED_AFTER = 2.years
  HARD_OUTDATED_AFTER = 3.years

  CACHE_VERSION_KEY = 'merchants/cache_version'.freeze

  # Duration of the caches built from the merchants, which also expire with
  # their {.cache_version}.
  CACHE_EXPIRES_IN = 6.hours

  # Merchants listed by page on the map and in the search results.
  PER_PAGE = 32

  # Version of every cache built from the merchants (filters, map markers,
  # countries, statistics). Pass it as the `version:` of these caches.
  #
  # @return [String]
  def self.cache_version
    Rails.cache.fetch(CACHE_VERSION_KEY) { SecureRandom.uuid }
  end

  # Expires every cache built from the merchants at once, by changing
  # their {.cache_version}. Called after each synchronization.
  def self.expire_cache!
    Rails.cache.write(CACHE_VERSION_KEY, SecureRandom.uuid)
  end

  # Sorted country codes of the available merchants.
  #
  # @return [Array<String>]
  def self.available_countries
    Rails.cache.fetch('MERCHANTS_FILTER:countries', expires_in: CACHE_EXPIRES_IN, version: cache_version) do
      available.where.not(country: [nil, '']).distinct.order(:country).pluck(:country)
    end
  end

  # Merchants count of each country with a valid ISO 3166 code.
  #
  # @return [Hash{String => Integer}]
  def self.count_by_country
    Rails.cache.fetch('MERCHANTS:count_by_country', expires_in: CACHE_EXPIRES_IN, version: cache_version) do
      counts = available.where.not(country: [nil, '']).group(:country).count

      counts.select { |country, _count| ISO3166::Country[country] }
    end
  end

  # Countries with enough merchants for their page to be indexed and linked:
  # the pages of the other countries are too thin for the search engines.
  #
  # @return [Array<String>]
  def self.countries_with_page
    countries_count = count_by_country.select { |_country, count| count >= COUNTRY_PAGE_MIN_MERCHANTS }

    countries_count.keys
  end

  # Finds a merchant from a {#to_param} value (`<public_identifier>-<slug>`).
  #
  # @param param [String] e.g. "123-my-shop" or "123~-my-shop"
  # @raise [ActiveRecord::RecordNotFound]
  def self.find_by_param!(param)
    identifier, slug = param.to_s.split('-', 2)
    identifier = identifier.to_s

    if (match = identifier.match(/\A(.+)#{WAY_IDENTIFIER_SUFFIX}\z/o))
      return find_by!(original_identifier: "way/#{match[1]}")
    end

    # Legacy numeric links are disambiguated by slug, with nodes winning conflicts.
    # The slug is compared against every locale, as URLs may hold a slug
    # generated from a name in any locale.
    merchants = where(identifier: identifier).to_a
    if slug && merchants.many?
      merchants = merchants.select do |merchant|
        I18n.available_locales.any? do |locale|
          slugify(merchant.name(locale: locale)) == slug
        end
      end
    end
    return merchants.first if merchants.one?

    node = merchants.find { it.original_identifier&.start_with?('node/') }
    return node if node

    raise ActiveRecord::RecordNotFound.new("Couldn't find #{name}", name)
  end

  # Merchants open at the given time, in their own time zone, from their
  # {#opening_slots}. The current minute of the week is computed in Ruby for
  # each time zone of the merchants, as SQLite does not know the time zones.
  #
  # @param time [Time]
  # @return [ActiveRecord::Relation<Merchant>]
  def self.open_at(time)
    time_zones = where.not(time_zone: nil).unscope(:order).distinct.pluck(:time_zone)
    return none if time_zones.empty?

    conditions = time_zones.map do |time_zone|
      minute = OpeningHours::Slots.minute_of_week(time.in_time_zone(time_zone))

      sanitize_sql([OPEN_IN_TIME_ZONE_SQL, { time_zone: time_zone, minute: minute }])
    end

    where(conditions.join(' OR '))
  end

  # Nodes and legacy records keep their historical identifier. Ways add
  # a suffix so their public URLs and API ids stay distinct.
  def public_identifier
    return identifier unless original_identifier&.start_with?('way/')

    "#{identifier}#{WAY_IDENTIFIER_SUFFIX}"
  end

  def to_param
    [public_identifier, slug].compact_blank.join('-')
  end

  def atm?
    category == 'atm'
  end

  # Whether Lightning requires a companion app, recorded in the `coins`
  # column by the synchronization next to the `lightning` name: the
  # merchant is otherwise handled as a classic Lightning one.
  def lightning_companion_app?
    coins.map(&:to_s).include?('lightning_companion_app')
  end

  # Coin names displayed on the site: the companion app variant replaces
  # the classic Lightning one.
  def displayed_coin_names
    names = coins.map(&:to_s)
    return names unless lightning_companion_app?

    names.reject { it == 'lightning' }
  end

  def recently_added?
    created_at >= RECENTLY_ADDED_PERIOD.ago
  end

  def might_be_outdated?
    outdated_level == :hard
  end

  # @return [Symbol] :unknown, :soft, :medium or :hard
  def outdated_level
    return :unknown unless last_survey_on

    case last_survey_on
    when MEDIUM_OUTDATED_AFTER.ago.to_date.. then :soft
    when HARD_OUTDATED_AFTER.ago.to_date.. then :medium
    else :hard
    end
  end

  def to_directory!
    directory = build_directory(
      name_en: name(locale: :en),
      description_en: description(locale: :en),
      name_fr: name(locale: :fr),
      description_fr: description(locale: :fr),
      enabled: false
    )

    directory.build_address(label: full_address) if full_address.present?

    # Only the coins handled by a wallet: the Lightning variants
    # (contactless, companion app) are not wallets of their own.
    (Array(coins).map(&:to_s) & CoinWallet.coins.keys).each do |coin|
      directory.coin_wallets.new(coin: coin)
    end

    all_contacts.each do |role, value|
      directory.contact_ways.new(role: role, value: value)
    end

    # Merchants can miss required fields for a `Directory` entry
    directory.save(validate: false)
    directory
  end

  def all_contacts
    traditional_contacts.merge(social_links)
  end

  # @return [Hash{Symbol => String}] filled social networks, e.g. `{ nostr: "https://..." }`
  def social_links
    SOCIAL_NETWORKS.index_with { public_send(:"contact_#{it}") }.compact_blank
  end

  private

  # The OSM reference (e.g. "node/123456") is stable across locales and name
  # edits, unlike the name itself.
  def identity_color_source
    original_identifier.presence || super
  end

  def assign_opening_slots
    self.opening_slots = opening_hours.present? ? OpeningHours::Slots.call(opening_hours) : nil
  end

  def assign_time_zone
    self.time_zone = TimeZoneFinder.call(country, latitude, longitude)
  end

  def traditional_contacts
    {
      phone: phone,
      email: email,
      website: website
    }.compact_blank
  end
end

# == Schema Information
#
# Table name: merchants
# Database name: primary
#
#  id                    :integer          not null, primary key
#  identifier            :string
#  original_identifier   :string
#  house_number          :string
#  street                :string
#  postcode              :string
#  city                  :string
#  country               :string
#  full_address          :string
#  website               :string
#  email                 :string
#  phone                 :string
#  coins                 :json             not null
#  bitcoin               :boolean          default(FALSE), not null
#  lightning             :boolean          default(FALSE), not null
#  monero                :boolean          default(FALSE), not null
#  june                  :boolean          default(FALSE), not null
#  contact_less          :boolean          default(FALSE), not null
#  icon                  :string           default("shop"), not null
#  category              :string
#  geometry              :json             not null
#  raw_feature           :json             not null
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  delivery              :boolean          default(FALSE), not null
#  delivery_zone         :string
#  opening_hours         :string
#  last_survey_on        :date
#  contact_session       :string
#  contact_signal        :string
#  contact_matrix        :string
#  contact_jabber        :string
#  contact_telegram      :string
#  contact_facebook      :string
#  contact_instagram     :string
#  contact_twitter       :string
#  contact_youtube       :string
#  contact_tiktok        :string
#  contact_linkedin      :string
#  contact_tripadvisor   :string
#  ask_kyc               :boolean
#  latitude              :float
#  longitude             :float
#  comments_count        :integer          default(0), not null
#  deleted_at            :datetime
#  contact_odysee        :string
#  contact_crowdbunker   :string
#  contact_francelibretv :string
#  continent_code        :string
#  contact_nostr         :string
#  silver                :boolean          default(FALSE), not null
#  gold                  :boolean          default(FALSE), not null
#  time_zone             :string
#  opening_slots         :json
#  description_en        :text
#  description_fr        :text
#  description_es        :text
#  description_de        :text
#  description_it        :text
#  name_en               :string
#  name_fr               :string
#  name_es               :string
#  name_de               :string
#  name_it               :string
#  name_pt               :string
#  description_pt        :text
#
# Indexes
#
#  index_merchants_on_bitcoin              (bitcoin)
#  index_merchants_on_category             (category)
#  index_merchants_on_continent_code       (continent_code)
#  index_merchants_on_country              (country)
#  index_merchants_on_created_at           (created_at)
#  index_merchants_on_deleted_at           (deleted_at)
#  index_merchants_on_full_address         (full_address)
#  index_merchants_on_identifier           (identifier)
#  index_merchants_on_june                 (june)
#  index_merchants_on_last_survey_on       (last_survey_on)
#  index_merchants_on_lightning            (lightning)
#  index_merchants_on_monero               (monero)
#  index_merchants_on_name_en              (name_en)
#  index_merchants_on_original_identifier  (original_identifier) UNIQUE
#  index_merchants_on_time_zone            (time_zone)
#  index_merchants_on_updated_at           (updated_at)
#
