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

  # Human readable location of a geocoder result, from the city
  # to the continent. French regions are translated.
  #
  # @param geocoder [Geocoder::Result::Base, nil] nil when the geocoder found nothing
  # @return [String, nil] nil when the location is unknown
  def formatted_geocoder_location(geocoder)
    return unless geocoder

    region = geocoder.region
    region = t("FR-#{region}", scope: 'regions') if geocoder.country_code == 'FR'

    parts = [
      geocoder.city,
      region,
      formatted_country(geocoder.country_code),
      t(geocoder.data['continentCode'], scope: 'continents')
    ]

    parts.compact_blank.join(', ').presence
  end
end
