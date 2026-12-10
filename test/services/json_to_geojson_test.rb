require 'test_helper'

class JSONToGeoJSONTest < ActiveSupport::TestCase
  setup do
    @geojson = JSONToGeoJSON.call(JSON.parse(file_fixture('overpass_api_response.json').read))
  end

  test 'should convert every element to a feature' do
    assert_equal 3, @geojson['features_count']
    assert_equal ['node/296731584', 'node/445766280', 'way/125059083'], @geojson['features'].pluck('id')
  end

  test 'should keep the tags as properties' do
    assert_equal 'Bitcoin Coffee', @geojson['features'].first.dig('properties', 'name')
  end

  test 'should locate a node at its coordinates' do
    assert_equal [14.4504882, 50.1033539], @geojson['features'].first.dig('geometry', 'coordinates')
  end

  test 'should locate a way at its center' do
    assert_equal [-61.4715638, 16.1999045], @geojson['features'].last.dig('geometry', 'coordinates')
  end
end
