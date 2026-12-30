require 'test_helper'

module Maps
  class GPXTest < ActionDispatch::IntegrationTest
    setup do
      FactoryBot.create(:merchant, :with_latlon, identifier: '123', original_identifier: 'way/123',
                                                 name: 'Merchant One', category: 'restaurant', country: 'FR',
                                                 coins: %i[monero bitcoin])
      FactoryBot.create(:merchant, :with_latlon, name: 'Merchant Two', category: 'restaurant', country: 'FR',
                                                 coins: %i[monero])
      FactoryBot.create(:merchant, :with_latlon, name: 'Merchant Three', category: 'cafe', country: 'FR',
                                                 coins: %i[monero])
      FactoryBot.create(:merchant, :with_latlon, name: 'Merchant Italy', country: 'IT', coins: %i[monero bitcoin june])
      travel_to Date.new(2025, 8, 31)

      get '/map/merchants.gpx', params: { coins: ['Monero'], category: 'restaurant', country: 'FR' }
    end

    test 'should download a GPX file named after the filters' do
      assert_response :ok
      assert_includes response.content_type, 'application/gpx+xml'
      assert_match(/attachment; filename=.*merchants_monero_restaurant_fr_2025-08-31.*\.gpx/,
                   response.headers['Content-Disposition'])
    end

    test 'should name the GPX document after the filters' do
      assert_includes response.body, '<name>Merchants - Monero - Restaurant - 🇫🇷 France - 2025-08-31 🚀</name>'
    end

    test 'should credit OpenStreetMap and its license' do
      assert_includes response.body, '<copyright author="OpenStreetMap contributors">'
      assert_includes response.body, '<license>https://opendatacommons.org/licenses/odbl/</license>'
    end

    test 'should give a waypoint for each filtered merchant' do
      assert_includes response.body, '<gpx'
      assert_equal 2, response.body.scan('<wpt').size
      assert_includes response.body, 'Merchant One'
      assert_includes response.body, 'Merchant Two'
      assert_includes response.body, '123~-merchant-one'
    end

    test 'should use the English name fallback in a French export' do
      get '/fr/map/merchants.gpx', params: { coins: ['Monero'], category: 'restaurant', country: 'FR' }

      assert_response :ok
      assert_includes response.body, 'Merchant One'
      assert_includes response.body, 'Merchant Two'
      assert_includes response.body, '/fr/merchants/123~-merchant-one'
    end
  end
end
