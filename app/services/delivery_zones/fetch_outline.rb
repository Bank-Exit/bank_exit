module DeliveryZones
  # Outline of a city, a department or a region, found by Nominatim.
  class FetchOutline < ApplicationService
    # Largest gap with the real outline, in degrees: a few kilobytes are enough
    # for a small map.
    PRECISION_BY_MODE = {
      'city' => 0.001,
      'department' => 0.005,
      'region' => 0.005
    }.freeze

    AREA_TYPES = %w[Polygon MultiPolygon].freeze

    attr_reader :delivery_zone

    # @param delivery_zone [DeliveryZone]
    def initialize(delivery_zone)
      @delivery_zone = delivery_zone
    end

    # @return [Hash, nil] GeoJSON geometry, a point for the places without
    #   outline. Nil when the zone is larger than a region or not found.
    def call
      return unless PRECISION_BY_MODE.key?(delivery_zone.mode)

      places = search_places.select { it['geojson'] }
      areas = places.select { AREA_TYPES.include?(it['geojson']['type']) }

      # An overseas region also has an area at sea, without ISO code.
      place = areas.find { it.dig('address', 'ISO3166-2-lvl4') } || areas.first || places.first
      place&.fetch('geojson')
    end

    private

    # The regions are found by their name: Nominatim does not know every code
    # of the application, e.g. FR-COR.
    def query
      return delivery_zone.value unless delivery_zone.region?

      region_code = delivery_zone.region_code
      I18n.t(region_code, scope: :regions, locale: :fr, default: region_code)
    end

    # @return [Array<Hash>]
    def search_places
      params = {
        polygon_geojson: 1,
        polygon_threshold: PRECISION_BY_MODE.fetch(delivery_zone.mode),
        # Not the area of a place with the same name in another country.
        countrycodes: delivery_zone.country_code&.downcase
      }

      Geocoder.search(query, params: params.compact).map(&:data)
    end
  end
end
