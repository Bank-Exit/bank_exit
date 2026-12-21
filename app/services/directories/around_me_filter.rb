module Directories
  class AroundMeFilter < DeliveryZonesFilter
    attr_reader :geocoder

    # @param geocoder [Geocoder::Result::Base] Nominatim location of the visitor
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
      {
        city: geocoder.city || geocoder.town,
        department: geocoder.data.dig('address', 'ISO3166-2-lvl6'),
        region: geocoder.data.dig('address', 'ISO3166-2-lvl4'),
        country: country_code,
        continent: COUNTRY_TO_CONTINENT[country_code]
      }
    end

    def country_code
      geocoder.country_code&.upcase
    end
  end
end
