module Merchants
  # Maps a GeoJSON feature from the Overpass API to the attributes
  # of the `merchants` table.
  class FeatureMapper
    # Stored coin name => predicate. Order matters: it is kept in
    # the `coins` column and compared when diffing merchant syncs.
    COIN_PREDICATES = {
      'bitcoin' => :bitcoin?,
      'lightning' => :lightning?,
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
        name: name,
        slug: slug,
        description: description,

        house_number: house_number,
        street: street,
        postcode: postcode,
        city: city,
        # As country is almost never returned by OSM, reverse
        # geocoding is used to assign the corresponding country
        # associated to a given lat/lon.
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

    def name
      properties['name'].presence ||
        properties['name:en'].presence ||
        properties['brand'] ||
        original_id
    end

    def slug
      name.parameterize
    end

    def description
      properties['description'] || properties['note']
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

    def coordinates
      @coordinates ||= if geometry.empty?
                         nil
                       elsif polygon?
                         # {
                         #   "coordinates": [
                         #     [
                         #       [7.7556551, 48.6221281],
                         #       ...
                         #     ]
                         #   ]
                         # }
                         geometry['coordinates'].first.first
                       else
                         # {
                         #   "coordinates": [7.7556551, 48.6221281],
                         # }
                         geometry['coordinates']
                       end
    end

    def polygon?
      geometry['type'] == 'Polygon'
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

    def lightning?
      properties['payment:lightning'] == 'yes'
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
      rescue Date::Error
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
