# Global settings: the constants are fixed in the code, the attributes are
# changed from the admin and stored in a single row, see {.current}.
class Setting < ApplicationRecord
  LIGHT_THEME_NAME = :bumblebee
  DARK_THEME_NAME = :'nord-night'

  MAX_DEFAULT_DESCRIPTION_LENGTH = 255

  MERCHANTS_FILTER_COINS = %i[monero bitcoin june silver gold].freeze

  BANK_EXIT_DEFAULT_USER_AGENT = 'Bank-Exit/2.x (sortiedebanque@tutamail.com)'.freeze

  # Each one has its `<feature>_enabled` attribute, see {FeatureFlag}.
  FEATURES = %i[comments analytics snowflakes nostr github ribbon].freeze

  # Views of the map when it loads, see `helpers/map_view.js`.
  MAP_VIEWS = %i[merchants visitor keep].freeze

  EMBED_THEMES = { 'light' => LIGHT_THEME_NAME, 'dark' => DARK_THEME_NAME }.freeze

  normalizes :embed_country, :embed_continent, with: -> { it.presence }
  normalizes :embed_coins, with: -> { it.compact_blank }
  # One relay per line in the form.
  normalizes :nostr_relays, with: -> { Array(it).flat_map(&:split).uniq }
  normalizes :nostr_base_url, with: -> { it.strip.chomp('/') }

  validates :merchants_sync_delay, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :map_zoom, numericality: { only_integer: true, in: 2..18 }
  validates :map_latitude, numericality: { in: -90..90 }
  validates :map_longitude, numericality: { in: -180..180 }
  validates :map_view, inclusion: { in: MAP_VIEWS.map(&:to_s) }
  validates :embed_theme, inclusion: { in: EMBED_THEMES.keys }
  validates :embed_coins, inclusion: { in: MERCHANTS_FILTER_COINS.map(&:to_s) }

  with_options if: :nostr_enabled? do
    validates :nostr_relays, presence: true
    validates :nostr_base_url, presence: true, url: true
    validate :nostr_relays_must_be_websocket_urls
  end

  # The only row, created by the migration of the table.
  def self.current
    Current.setting_record ||= sole
  end

  def merchants_sync_disabled?
    !merchants_sync_enabled?
  end

  private

  def nostr_relays_must_be_websocket_urls
    errors.add(:nostr_relays, :invalid_url) unless nostr_relays.all?(%r{\Awss?://\S+\z})
  end
end

# == Schema Information
#
# Table name: settings
# Database name: primary
#
#  id                     :integer          not null, primary key
#  merchants_sync_enabled :boolean          default(TRUE), not null
#  merchants_sync_delay   :integer          default(10), not null
#  map_zoom               :integer          default(5), not null
#  map_latitude           :float            default(45.7831), not null
#  map_longitude          :float            default(3.0824), not null
#  map_view               :string           default("keep"), not null
#  map_gesture_handling   :boolean          default(FALSE), not null
#  embed_theme            :string           default("light"), not null
#  embed_country          :string
#  embed_continent        :string
#  embed_coins            :json             not null
#  embed_gesture_handling :boolean          default(TRUE), not null
#  embed_fit_bounds       :boolean          default(FALSE), not null
#  embed_clusters         :boolean          default(TRUE), not null
#  embed_attribution      :boolean          default(TRUE), not null
#  comments_enabled       :boolean          default(FALSE), not null
#  analytics_enabled      :boolean          default(FALSE), not null
#  snowflakes_enabled     :boolean          default(FALSE), not null
#  nostr_enabled          :boolean          default(FALSE), not null
#  github_enabled         :boolean          default(FALSE), not null
#  ribbon_enabled         :boolean          default(FALSE), not null
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  nostr_relays           :json             not null
#  nostr_base_url         :string           default("https://njump.to"), not null
#
