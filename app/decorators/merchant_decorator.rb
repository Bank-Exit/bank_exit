class MerchantDecorator < ProfessionalDecorator
  include Rails.application.routes.url_helpers

  # Stored coin name => ticker.
  TICKERS = {
    bitcoin: 'BTC',
    monero: 'XMR',
    lightning: 'BTC-LN',
    lightning_contactless: 'BTC-LN',
    june: 'G1',
    silver: 'XAG',
    gold: 'XAU'
  }.freeze

  # Merchant predicate => `Coin` identifier.
  COIN_IDENTIFIERS = {
    monero?: 'monero',
    june?: 'june',
    bitcoin?: 'bitcoin',
    lightning?: 'bitcoin-lightning-network',
    contact_less?: 'bitcoin-lightning-network-contactless',
    silver?: 'silver',
    gold?: 'gold'
  }.freeze

  META_DESCRIPTION_LENGTH = 150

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

  def contact?
    phone? || email? || website? || social_networks?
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

  # @param start [Array<Float>] latitude and longitude of the start
  # @return [String]
  def google_maps_itinerary_url(start)
    query = {
      api: 1,
      origin: start.join(','),
      destination: "#{latitude},#{longitude}",
      travelmode: 'driving'
    }.to_query

    "https://www.google.com/maps/dir/?#{query}"
  end

  # @param start [Array<Float>] latitude and longitude of the start
  # @return [String]
  def osmand_itinerary_url(start)
    query = {
      start: start.join(','),
      finish: "#{latitude},#{longitude}",
      profile: 'car'
    }.to_query

    "https://osmand.net/map/?#{query}"
  end

  # Mappy does not document this URL: it was checked on fr.mappy.com, which
  # geocodes both coordinates and computes the route by car. Without start, it
  # shows its home page.
  #
  # @param start [Array<Float>] latitude and longitude of the start
  # @return [String]
  def mappy_itinerary_url(start)
    "https://fr.mappy.com/itineraire#/recherche/#{start.join(',')}/#{latitude},#{longitude}"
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
      popup_path: merchant_popup_path(identifier)
    }
  end

  def pretty_coins
    identifiers = COIN_IDENTIFIERS.filter_map { |predicate, identifier| identifier if public_send(predicate) }

    Coin.find_all(identifiers)
  end

  # Description for the search engines: a sentence built from the coins,
  # category and location of the merchant, followed by its own description.
  #
  # @return [String] e.g. "Foo accepts payments in Monero. Bakery, Paris, France. Fresh bread"
  def meta_description
    details = [summary, description].compact_blank.join('. ')

    "#{accepted_coins_sentence} #{details}".squish.truncate(META_DESCRIPTION_LENGTH)
  end

  private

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
