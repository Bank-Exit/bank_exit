require 'test_helper'

module DeliveryZones
  class FetchOutlineTest < ActiveSupport::TestCase
    Place = Data.define(:data)

    AREA = { 'type' => 'Polygon', 'coordinates' => [[[0, 0], [0, 1], [1, 1], [0, 0]]] }.freeze
    AREA_AT_SEA = { 'type' => 'Polygon', 'coordinates' => [[[5, 5], [5, 9], [9, 9], [5, 5]]] }.freeze
    POINT = { 'type' => 'Point', 'coordinates' => [0, 0] }.freeze

    WITH_ISO_CODE = { 'address' => { 'ISO3166-2-lvl4' => 'FR-972' } }.freeze

    {
      'the area rather than the point' => [[{ 'geojson' => POINT }, { 'geojson' => AREA }], AREA],
      'the area with an ISO code first' => [
        [{ 'geojson' => AREA_AT_SEA }, { 'geojson' => AREA, **WITH_ISO_CODE }], AREA
      ],
      'the point without area' => [[{ 'geojson' => POINT }], POINT],
      'nothing without geometry' => [[{ 'address' => {} }], nil],
      'nothing without place' => [[], nil]
    }.each do |description, (places, expected)|
      test "should return #{description}" do
        outline = fetch_outline({ mode: :city, value: 'Paris' }, places: places)

        expected ? assert_equal(expected, outline) : assert_nil(outline)
      end
    end

    {
      { mode: :city, value: 'Rennes' } => 'Rennes',
      { mode: :department, value: 'FR-42 France' } => 'FR-42 France',
      { mode: :region, value: 'FR-COR', region_code: 'FR-COR' } => 'Corse'
    }.each do |attributes, expected|
      test "should search the #{attributes[:mode]} as #{expected}" do
        queries = []
        fetch_outline(attributes, queries: queries)

        assert_equal [expected], queries
      end
    end

    test 'should only search the places of the country of the zone' do
      searched_params = nil
      search = lambda do |_original, _query, params:|
        searched_params = params
        []
      end

      stub_method(Geocoder, :search, search) do
        FetchOutline.call(DeliveryZone.new(mode: :city, value: 'Zurich', country_code: 'CH'))
      end

      assert_equal 'ch', searched_params[:countrycodes]
    end

    %i[country continent world].each do |mode|
      test "should not search the outline of a #{mode}" do
        queries = []

        assert_nil fetch_outline({ mode: mode }, queries: queries)
        assert_empty queries
      end
    end

    private

    # @param queries [Array<String>] filled with the searched places
    def fetch_outline(attributes, places: [], queries: [])
      search = lambda do |_original, query, **|
        queries << query
        places.map { |data| Place.new(data:) }
      end

      stub_method(Geocoder, :search, search) do
        FetchOutline.call(DeliveryZone.new(attributes))
      end
    end
  end
end
