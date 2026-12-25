module DeliveryZonesHelper
  # South-west and north-east corners of the view of each continent. The ones
  # of its countries would be too large: Europe holds the whole of Russia.
  CONTINENT_BOUNDS = {
    'EU' => [[36, -12], [65.5, 42]],
    'AF' => [[-35, -18], [38, 52]],
    'NA' => [[7, -140], [72, -52]],
    'SA' => [[-56, -82], [13, -34]],
    'AS' => [[-11, 26], [55, 150]],
    'OC' => [[-48, 110], [0, 180]],
    'AN' => [[-85, -180], [-60, 180]]
  }.freeze

  def french_departments_select_helper
    t('departments').map do |row|
      department_number = row[0].to_s.delete('FR-')
      ["#{row[1]} (#{department_number})", "#{row[0]} France"]
    end
  end

  def french_regions_select_helper
    t('regions').map do |row|
      [row[1], row[0]]
    end
  end

  def continents_select_helper
    t('continents').map do |row|
      [row[1], row[0]]
    end
  end

  # Name of a city, a department or a region. The first two are shown as they
  # were given until they are geocoded, see {GeocodeJob}.
  #
  # @param delivery_zone [DeliveryZone]
  # @return [String]
  def delivery_zone_name(delivery_zone)
    # e.g. "Montcuq, Cahors, Lot, France", from the suggestions of the form.
    return delivery_zone.city_name || delivery_zone.value.split(',').first if delivery_zone.city?
    return t(delivery_zone.region_code, scope: 'regions') if delivery_zone.region?

    # e.g. "FR-75 France", see {#french_departments_select_helper}.
    department_code = delivery_zone.department_code || delivery_zone.value.split.first
    t(department_code, scope: 'departments', default: delivery_zone.value)
  end

  # Human readable location of a Nominatim result, from the city
  # to the continent. French regions are translated.
  #
  # @param geocoder [Geocoder::Result::Base, nil] nil when the geocoder found nothing
  # @return [String, nil] nil when the location is unknown
  def formatted_geocoder_location(geocoder)
    return unless geocoder

    country_code = geocoder.country_code&.upcase
    continent_code = COUNTRY_TO_CONTINENT[country_code]

    parts = [
      geocoder.city || geocoder.town,
      geocoder_region(geocoder),
      formatted_country(country_code),
      (t(continent_code, scope: 'continents') if continent_code)
    ]

    parts.compact_blank.join(', ').presence
  end

  # Zones given to `map/delivery_zones_controller.js`.
  #
  # @param delivery_zones [Enumerable<DeliveryZone>]
  # @return [Array<Hash>] without the zones whose outline was not found. Empty
  #   when one of them is the world, which needs no map
  def delivery_zones_for_map(delivery_zones)
    return [] if delivery_zones.any?(&:world?)

    delivery_zones.filter_map { delivery_zone_for_map(it) }
  end

  private

  def delivery_zone_for_map(delivery_zone)
    if delivery_zone.country?
      { countries: numeric_country_codes([delivery_zone.country_code]) }
    elsif delivery_zone.continent?
      continent_code = delivery_zone.continent_code
      country_codes = COUNTRY_TO_CONTINENT.select { |_country, continent| continent == continent_code }.keys

      { countries: numeric_country_codes(country_codes), bounds: CONTINENT_BOUNDS[continent_code] }
    elsif delivery_zone.outline
      { outline: delivery_zone.outline }
    end
  end

  # ISO 3166-1 numeric codes, which identify the countries of the outlines.
  # Kosovo has none.
  def numeric_country_codes(country_codes)
    country_codes.filter_map { ISO3166::Country[it]&.number }
  end

  # Nominatim names the regions in English: the French ones are translated
  # from their ISO 3166-2 code, when the locales list it.
  def geocoder_region(geocoder)
    region_code = geocoder.data.dig('address', 'ISO3166-2-lvl4')
    return geocoder.state unless region_code&.start_with?('FR-')

    t(region_code, scope: 'regions', default: geocoder.state)
  end
end
