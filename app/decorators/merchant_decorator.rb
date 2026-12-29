class MerchantDecorator < ProfessionalDecorator
  include Rails.application.routes.url_helpers

  # Stored coin name => ticker. The companion app name is omitted:
  # `Merchants::FeatureMapper` always records the `lightning` name next
  # to it, which already gives the BTC-LN ticker.
  TICKERS = {
    bitcoin: 'BTC',
    monero: 'XMR',
    lightning: 'BTC-LN',
    lightning_contactless: 'BTC-LN',
    june: 'G1',
    silver: 'XAG',
    gold: 'XAU'
  }.freeze

  # Coin name of the `coins` column => `Coin` identifier.
  COIN_NAME_IDENTIFIERS = {
    'bitcoin' => 'bitcoin',
    'lightning' => 'bitcoin-lightning-network',
    'lightning_companion_app' => 'bitcoin-lightning-network-companion-app',
    'lightning_contactless' => 'bitcoin-lightning-network-contactless',
    'monero' => 'monero',
    'june' => 'june',
    'silver' => 'silver',
    'gold' => 'gold'
  }.freeze

  # @param category [String, nil]
  # @return [String]
  def self.friendly_category(category)
    return I18n.t('unknown') if category.blank?

    I18n.t("categories.#{category}", default: category.titleize)
  end

  def friendly_category
    self.class.friendly_category(category)
  end

  def address?
    full_address.present? || country.present?
  end

  def address_lines(multiline: true, show_country: true, show_flag: true)
    lines =
      if multiline
        [
          [house_number, street].compact_blank.join(' '),
          [postcode, city].compact_blank.join(' ')
        ]
      else
        [
          [house_number, street, postcode, city].compact_blank.join(' ')
        ]
      end

    lines << formatted_country(show_flag:) if show_country

    lines.compact_blank
  end

  def formatted_country(show_flag: true, show_label: true)
    CountryPresenter
      .new(country)
      .display(show_flag:, show_label:)
  end

  def social_networks?
    social_links.any?
  end

  # @return [Array<Array(String, Array<String>)>] see {OpeningHoursPresenter#schedule}
  def opening_hours_schedule
    OpeningHoursPresenter.new(opening_hours).schedule
  end

  # Finds the line of {#opening_hours_schedule} which makes the merchant open
  # at its own local time. Without a {Merchant#time_zone}, the one of the
  # country is used: when it has several ones, they must all give the same
  # line, to never wrongly display the merchant as open.
  #
  # @return [Integer, nil] `nil` when the merchant is closed or unknown
  def open_schedule_index
    schedule_index_in_all_time_zones(:open_rule_index)
  end

  # Finds the line of {#opening_hours_schedule} which explicitly closes the
  # merchant today (e.g. `Su off`), like {#open_schedule_index}.
  #
  # @return [Integer, nil] `nil` when the merchant is open or unknown
  def closed_schedule_index
    schedule_index_in_all_time_zones(:closed_rule_index)
  end

  def osm_link
    "https://www.openstreetmap.org/#{original_identifier}"
  end

  # The `q` parameter is not in RFC 5870, but the navigation apps read it to
  # pin the merchant with its name.
  #
  # @return [String]
  def geo_uri
    coordinates = "#{latitude},#{longitude}"

    "geo:#{coordinates}?q=#{coordinates}(#{ERB::Util.url_encode(name)})"
  end

  def ticker_coins
    coins.filter_map { TICKERS[it.to_sym] }.uniq
  end

  def all_links
    [*social_links.values, osm_link]
  end

  def to_osm_map
    {
      icon: icon,
      latitude: latitude,
      longitude: longitude,
      coins: coins,
      popup_path: merchant_popup_path(public_identifier)
    }
  end

  # Every accepted coin, e.g. for the meta description.
  def pretty_coins
    coins_for(coins)
  end

  # The coins displayed on the merchant page, selected by the model from
  # the coin names.
  def displayed_coins
    coins_for(displayed_coin_names)
  end

  # Description for the search engines: a sentence built from the coins,
  # category and location of the merchant, followed by its own description.
  #
  # @return [String] e.g. "Foo accepts payments in Monero. Bakery, Paris, France. Fresh bread"
  def meta_description
    details = [summary, description].compact_blank.join('. ')

    "#{accepted_coins_sentence} #{details}".squish.truncate(SEOHelper::META_DESCRIPTION_LENGTH)
  end

  private

  # @param names [Array<String>] coin names of the `coins` column
  # @return [Array<Coin>] the coins of these names, in the YAML file order
  def coins_for(names)
    Coin.find_all(names.map(&:to_s).filter_map { COIN_NAME_IDENTIFIERS[it] })
  end

  def accepted_coins_sentence
    coin_names = pretty_coins.map { it.bitcoin_ln? ? 'Bitcoin Lightning' : it.name }.uniq
    return "#{name}." if coin_names.empty?

    I18n.t('merchants.show.meta_description', name: name, coins: coin_names.to_sentence)
  end

  # @return [String] e.g. "Bakery, Paris, France"
  def summary
    [
      (friendly_category if category?),
      city,
      (formatted_country(show_flag: false) if country?)
    ].compact_blank.join(', ')
  end

  # @param checker_method [Symbol] class method of {OpeningHours::Checker}
  # @return [Integer, nil] `nil` when the time zones give different lines
  def schedule_index_in_all_time_zones(checker_method)
    indexes = local_times.map { OpeningHours::Checker.public_send(checker_method, opening_hours, it) }.uniq

    indexes.first unless indexes.many?
  end

  # @return [Array<ActiveSupport::TimeWithZone>] current time in the time zone
  #   of the merchant, else in each time zone of the country, empty when the
  #   country is unknown
  def local_times
    now = Time.current
    return [now.in_time_zone(time_zone)] if time_zone?

    time_zones = TZInfo::Country.get(country.to_s.upcase).zone_identifiers

    time_zones.map { now.in_time_zone(it) }
  rescue TZInfo::InvalidCountryCode
    []
  end
end
