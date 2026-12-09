require 'test_helper'

module Merchants
  class FeatureMapperTest < ActiveSupport::TestCase
    test 'delivery zone should be read from delivery:zone' do
      assert_equal 'Paris', delivery_zone('delivery:zone' => 'Paris')
    end

    test 'delivery zone should be read from delivery:area' do
      assert_equal 'Paris', delivery_zone('delivery:area' => 'Paris')
    end

    test 'delivery zone should prefer delivery:zone to delivery:area' do
      assert_equal 'Paris', delivery_zone('delivery:zone' => 'Paris', 'delivery:area' => 'France')
    end

    test 'delivery zone should skip a blank delivery:zone' do
      assert_equal 'France', delivery_zone('delivery:zone' => '', 'delivery:area' => 'France')
    end

    test 'delivery zone should be nil without any key' do
      assert_nil delivery_zone({})
    end

    private

    def delivery_zone(properties)
      feature = {
        'type' => 'Feature',
        'id' => 'node/123456789',
        'properties' => { 'name' => 'Foobar', 'delivery' => 'yes', **properties },
        'geometry' => { 'type' => 'Point', 'coordinates' => [1.1111111, 48.48484848] }
      }

      FeatureMapper.new(feature).to_h[:delivery_zone]
    end
  end
end
