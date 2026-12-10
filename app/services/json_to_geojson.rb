# This service is responsible to convert a JSON structured file
# from Overpass API, which cannot return GeoJSON, to a GeoJSON
# whose features are mapped to the merchants.
class JSONToGeoJSON < ApplicationService
  attr_reader :json

  def initialize(json)
    @json = json
  end

  def call
    {
      type: 'FeatureCollection',
      generator: "#{json['generator']} - Note: converted to GeoJSON by manual script",
      timestamp: json.dig('osm3s', 'timestamp_osm_base'),
      copyright: json.dig('osm3s', 'copyright'),
      features_count: elements.count,
      features: elements.map { feature(it) }
    }.deep_stringify_keys
  end

  private

  def elements
    json['elements']
  end

  def feature(element)
    {
      type: 'Feature',
      id: "#{element['type']}/#{element['id']}",
      properties: element['tags'],
      geometry: {
        type: 'Point',
        coordinates: coordinates(element)
      }
    }
  end

  # Nodes have their own coordinates, ways the ones of their
  # `center`, returned by the `out center` of the query.
  def coordinates(element)
    point = element['center'] || element

    [point['lon'], point['lat']]
  end
end
