module Merchants
  # Maps a GeoJSON feature from the Overpass API to the attributes
  # of the `merchants` table.
  class FeatureMapper
    # Stored coin name => predicate. Order matters: it is kept in
    # the `coins` column and compared when diffing merchant syncs.
    COIN_PREDICATES = {
      'bitcoin' => :bitcoin?,
      'lightning' => :lightning?,
      'lightning_companion_app' => :lightning_companion_app?,
      'lightning_contactless' => :contact_less?,
      'monero' => :monero?,
      'june' => :june?,
      'silver' => :silver?,
      'gold' => :gold?
    }.freeze
    private_constant :COIN_PREDICATES

    # eg: check_date, check_date:currency:XMR, ..., survey:date:currencies
    SURVEY_DATE_KEYS = %w[check_date survey:date].product(
      ['', ':currency:XMR', ':currency:XBT', ':currency:XG1', ':currencies']
    ).map(&:join).freeze
    private_constant :SURVEY_DATE_KEYS

    attr_reader :feature

    def initialize(feature)
      @feature = feature
    end

    # @return [Hash{Symbol => Object}] attributes ready to be upserted
    def to_h
      {
        identifier: identifier,
        original_identifier: original_id,
        **names,
        **descriptions,

        house_number: house_number,
        street: street,
        postcode: postcode,
        city: city,
        # No country: OSM almost never gives it, it is assigned from the
        # coordinates by `Merchants::AssignCountry`.
        full_address: full_address.presence,

        website: website,
        email: email,
        phone: phone,

        coins: coins,
        bitcoin: bitcoin?,
        lightning: lightning?,
        monero: monero?,
        june: june?,
        contact_less: contact_less?,
        silver: silver?,
        gold: gold?,

        latitude: latitude,
        longitude: longitude,

        **social_contacts,

        ask_kyc: ask_kyc,

        delivery: delivery?,
        delivery_zone: delivery_zone,
        opening_hours: opening_hours,
        last_survey_on: last_survey_on,

        icon: icon,
        category: category,
        geometry: geometry,
        raw_feature: feature
      }
    end

    private

    # eg: node/58062559
    def original_id
      feature['id']
    end

    # eg: node/58062559 => 58062559
    def identifier
      original_id.split('/').last
    end

    # One `name_<locale>` column per available locale, filled with the
    # `name:<locale>` key of the same locale only: a column without its own
    # key stays nil and falls back on the English column at read time (I18n
    # fallbacks). The English column additionally holds the plain `name` key,
    # then `brand`, then the first present `name:<locale>` value — a present
    # but untranslated text is preferred to none — then the identifier, so
    # every reader finds a name whenever a name key exists. The original OSM
    # `name` key remains available in `raw_feature`.
    #
    # @return [Hash{Symbol => String, nil}] column name => name
    def names
      I18n.available_locales.to_h do |locale|
        [:"name_#{locale}", name_for(locale)]
      end
    end

    def name_for(locale)
      own = properties["name:#{locale}"].presence
      return own if own || locale != I18n.default_locale

      english_name
    end

    # Text of the English column when it has no own `name:en` key.
    def english_name
      properties['name'].presence ||
        properties['brand'].presence ||
        first_localized_name ||
        original_id
    end

    # First present `name:<locale>` value, in the available locales order,
    # else nil.
    def first_localized_name
      I18n.available_locales.map(&:to_s).filter_map do |locale|
        properties["name:#{locale}"].presence
      end.first
    end

    # One `description_<locale>` column per available locale, filled with the
    # `description:<locale>` key of the same locale only: a column without
    # its own key stays nil and falls back on the English column at read
    # time (I18n fallbacks). The English column additionally holds the plain
    # `description` key, then the first present `description:<locale>` value
    # — a present but untranslated text is preferred to none — then `note`,
    # so every reader finds a text whenever a description key exists.
    #
    # @return [Hash{Symbol => String, nil}] column name => description
    def descriptions
      I18n.available_locales.to_h do |locale|
        [:"description_#{locale}", description_for(locale)]
      end
    end

    def description_for(locale)
      own = properties["description:#{locale}"].presence
      return own if own || locale != I18n.default_locale

      english_description
    end

    # Text of the English column when it has no own `description:en` key.
    def english_description
      properties['description'].presence ||
        first_localized_description ||
        properties['note'].presence
    end

    # First present `description:<locale>` value, in the available locales
    # order, else nil.
    def first_localized_description
      I18n.available_locales.map(&:to_s).filter_map do |locale|
        properties["description:#{locale}"].presence
      end.first
    end

    # Address

    def full_address
      <<~STRING.squish
        #{house_number} #{street}
        #{postcode} #{city}
      STRING
    end

    def house_number
      properties['addr:housenumber'] || properties['contact:housenumber']
    end

    def street
      properties['addr:street'] ||
        properties['contact:street'] ||
        properties['addr:place']
    end

    def postcode
      properties['addr:postcode'] || properties['contact:postcode']
    end

    def city
      properties['addr:city'] || properties['contact:city']
    end

    # Coordinates

    def latitude
      return unless coordinates

      coordinates[1]
    end

    def longitude
      return unless coordinates

      coordinates[0]
    end

    # Point of the feature: `[longitude, latitude]`.
    def coordinates
      geometry['coordinates']
    end

    # Contact

    def website
      value = properties['website'] || properties['contact:website']

      return unless value

      value.split('?').first
    end

    def email
      properties['email'] || properties['contact:email']
    end

    def phone
      keys = %w[
        phone contact:phone
        mobile contact:mobile phone:mobile
      ]

      value = properties.values_at(*keys).find(&:present?)

      return unless value

      value.split(';').first
    end

    # Social networks

    # @return [Hash{Symbol => String, nil}] e.g. `{ contact_nostr: "https://...", ... }`
    def social_contacts
      Merchant::SOCIAL_NETWORKS.to_h do |network|
        [:"contact_#{network}", SocialUrlPrefixer.call(network, social_contact_value(network))]
      end
    end

    def social_contact_value(network)
      value = properties["contact:#{network}"]
      # X was formerly named Twitter on OSM.
      network == :twitter ? value || properties['contact:x'] : value
    end

    # Coins

    def coins
      COIN_PREDICATES.filter_map { |coin, predicate| coin if send(predicate) }
    end

    def bitcoin?
      return false if properties['payment:onchain'] == 'no'

      properties['currency:XBT'] == 'yes' || properties['payment:onchain'] == 'yes'
    end

    # Lightning is also accepted when it requires a companion app: the
    # merchant is handled as a classic Lightning one, the condition is
    # only displayed from the `lightning_companion_app` coin name.
    def lightning?
      properties['payment:lightning'] == 'yes' || lightning_companion_app?
    end

    def lightning_companion_app?
      properties['payment:lightning:requires_companion_app'] == 'yes'
    end

    def contact_less?
      properties['payment:lightning_contactless'] == 'yes'
    end

    def june?
      properties['currency:XG1'] == 'yes' ||
        properties['currency:June'] == 'yes'
    end

    def monero?
      properties['currency:XMR'] == 'yes'
    end

    def silver?
      properties['payment:silver'] == 'yes'
    end

    def gold?
      properties['payment:gold'] == 'yes'
    end

    # KYC

    def ask_kyc
      return nil unless properties['payment:kyc']

      properties['payment:kyc'] == 'yes'
    end

    # Delivery

    def delivery?
      properties['delivery'] == 'yes'
    end

    # Both keys are used on OSM, `delivery:zone` is preferred.
    def delivery_zone
      properties['delivery:zone'].presence || properties['delivery:area'].presence
    end

    def opening_hours
      properties['opening_hours']
    end

    # Most recent valid survey date, ignoring dates in the future.
    def last_survey_on
      dates = properties.values_at(*SURVEY_DATE_KEYS).compact_blank.filter_map do |value|
        date = Date.parse(value)
        date unless date.future?
      rescue ArgumentError # Also raised for a value which is too long
        nil
      end

      dates.max&.to_s
    end

    # Misc

    # Match an icon according to the deduced category.
    # See `spritesheet.svg` for available SVG.
    def icon
      @icon ||= MerchantIcon.call(category)
    end

    def category
      @category ||= ExtractCategory.call(properties)
    end

    def geometry
      feature['geometry']
    end

    def properties
      feature['properties']
    end
  end
end
