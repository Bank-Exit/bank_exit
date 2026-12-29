require 'test_helper'

class OverpassAPITest < ActiveSupport::TestCase
  COIN_TAGS = %w[
    currency:XBT
    payment:lightning
    payment:lightning:requires_companion_app
    payment:lightning_contactless
    currency:XMR
    currency:XG1
    currency:June
    payment:silver
    payment:gold
  ].freeze

  test 'should query every supported coin on nodes and ways' do
    overpass_query = nil
    fetch = lambda do |_original, _path, query:|
      overpass_query = query.fetch(:data)
      { 'elements' => [{}] }
    end

    stub_method(OverpassAPI, :get, fetch) { OverpassAPI.new.fetch_merchants }

    assert_not_nil overpass_query
    COIN_TAGS.each do |tag|
      assert_includes overpass_query, %(node["#{tag}"="yes"];)
      assert_includes overpass_query, %(way["#{tag}"="yes"];)
    end
  end
end
