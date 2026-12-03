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
        region: region_code,
        country: country_code,
        continent: COUNTRY_TO_CONTINENT[country_code]
      }
      return location unless country_code == 'FR'

      location.merge(department: french_department_code)
    end

    def city_name
      geocoder.city || geocoder.town
    end

    def country_code
      geocoder.country_code&.upcase
    end

    # ISO 3166-2 code of the region (e.g. `FR-IDF`), as the :ipapi_com
    # lookup only returns its subdivision part (e.g. `IDF`).
    def region_code
      return if country_code.blank? || geocoder.region.blank?

      "#{country_code}-#{geocoder.region}"
    end

    # Second geocoder call to retrieve french department
    # as it is not returned by :ipapi_com lookup
    def french_department_code
      result = Geocoder.search("#{city_name}, #{country_code}")&.first
      result&.data&.dig('address', 'ISO3166-2-lvl6')
    end
  end
end
