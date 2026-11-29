class MerchantDecorator < ProfesionalDecorator
  include Rails.application.routes.url_helpers

  TICKERS = {
    bitcoin: 'BTC',
    monero: 'XMR',
    lightning: 'BTC-LN',
    june: 'G1'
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

  def friendly_category
    return I18n.t('unknown') if category.blank?

    I18n.t("categories.#{category}", default: category&.titleize)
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

  def opening_hours_sentences
    @opening_hours_sentences ||= OpeningHoursParser.call(opening_hours)
  end

  def osm_link
    "https://www.openstreetmap.org/#{original_identifier}"
  end

  def ticker_coins
    coins.map do |coin|
      TICKERS[coin.to_sym]
    end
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

  def might_be_outdated?
    return false unless object.last_survey_on

    last_survey_on.before?(3.years.ago)
  end

  def outdated_level
    return :unknown unless object.last_survey_on

    delta_days = (Date.current - object.last_survey_on).to_i

    case delta_days
    when 0..730 then :soft # 0 => 2 years
    when 730..1095 then :medium # 2 years => 3 years
    else
      :hard # over 3 years
    end
  end

  def pretty_coins
    identifiers = COIN_IDENTIFIERS.filter_map { |predicate, identifier| identifier if public_send(predicate) }

    Coin.where(identifiers, decorate: true)
  end
end
