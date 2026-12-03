module Directories
  class AroundMeFilter < DeliveryZonesFilter
    attr_reader :geocoder

    def initialize(relation, geocoder)
      super(relation)
      @geocoder = geocoder
    end

    def call
      deliverable_to(location)
    end

    private

    # @return [Hash{Symbol => String, nil}] delivery zone mode => location value.
    def location
      location = {
        city: city_name,
        region: geocoder.region,
        country: country_code,
        continent: COUNTRY_TO_CONTINENT[country_code]
      }
      return location unless country_code == 'FR'

      location.merge(department: french_department_code, region: french_region_code)
    end

    def city_name
      geocoder.city || geocoder.town
    end

    def country_code
      geocoder.country_code&.upcase
    end

    # Second geocoder call to retrieve french department
    # as it is not returned by :ipapi_com lookup
    def french_department_code
      result = Geocoder.search("#{city_name}, #{country_code}")&.first
      result&.data&.dig('address', 'ISO3166-2-lvl6')
    end

    def french_region_code
      I18n.t('regions').find { it[0].ends_with?(geocoder.region) }.first.to_s
    end
  end
end
