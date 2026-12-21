module DeliveryZonesHelper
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

  private

  # Nominatim names the regions in English: the French ones are translated
  # from their ISO 3166-2 code, when the locales list it.
  def geocoder_region(geocoder)
    region_code = geocoder.data.dig('address', 'ISO3166-2-lvl4')
    return geocoder.state unless region_code&.start_with?('FR-')

    t(region_code, scope: 'regions', default: geocoder.state)
  end
end
