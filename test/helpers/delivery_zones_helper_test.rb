require 'test_helper'

class DeliveryZonesHelperTest < ActionView::TestCase
  include AddressesHelper

  # Geocoder results define their attributes lazily, so use a value
  # object with the same interface instead of a real result.
  Location = Data.define(:city, :town, :state, :country_code, :data) do
    def initialize(city: 'Lyon', town: nil, state: 'Auvergne-Rhône-Alpes', country_code: 'fr',
                   data: { 'address' => { 'ISO3166-2-lvl4' => 'FR-ARA' } })
      super
    end
  end

  test 'should format a French location' do
    assert_equal 'Lyon, Auvergne-Rhône-Alpes, 🇫🇷 France, Europe', formatted_location(Location.new)
  end

  test 'should translate the French region from its code' do
    location = Location.new(state: 'Auvergne-Rhone-Alpes')

    assert_equal 'Lyon, Auvergne-Rhône-Alpes, 🇫🇷 France, Europe', formatted_location(location)
  end

  test 'should format a foreign location' do
    location = Location.new(city: 'Berlin', state: 'Berlin', country_code: 'de',
                            data: { 'address' => { 'ISO3166-2-lvl4' => 'DE-BE' } })

    assert_equal 'Berlin, Berlin, 🇩🇪 Germany, Europe', formatted_location(location)
  end

  test 'should format a small town' do
    assert_equal 'Jossigny, Auvergne-Rhône-Alpes, 🇫🇷 France, Europe',
                 formatted_location(Location.new(city: nil, town: 'Jossigny'))
  end

  test 'should format a location without city' do
    assert_equal 'Auvergne-Rhône-Alpes, 🇫🇷 France, Europe', formatted_location(Location.new(city: nil))
  end

  test 'should format a location without country' do
    assert_nil formatted_location(Location.new(city: nil, state: nil, country_code: nil, data: {}))
  end

  test 'should show a country on the map by its numeric code' do
    delivery_zone = DeliveryZone.new(mode: :country, country_code: 'FR')

    assert_equal [{ countries: ['250'] }], delivery_zones_for_map([delivery_zone])
  end

  test 'should show the countries of a continent on the map' do
    zone = delivery_zones_for_map([DeliveryZone.new(mode: :continent, continent_code: 'EU')]).sole

    assert_includes zone[:countries], '250'
    assert_not_includes zone[:countries], '392' # Japan
    assert_equal DeliveryZonesHelper::CONTINENT_BOUNDS['EU'], zone[:bounds]
  end

  test 'should show a city on the map by its stored outline' do
    outline = { 'type' => 'Point', 'coordinates' => [2.35, 48.85] }
    delivery_zones = [DeliveryZone.new(mode: :city, outline: outline), DeliveryZone.new(mode: :city)]

    assert_equal [{ outline: outline }], delivery_zones_for_map(delivery_zones)
  end

  test 'should need no map when one of the zones is the world' do
    delivery_zones = [DeliveryZone.new(mode: :country, country_code: 'FR'), DeliveryZone.new(mode: :world)]

    assert_empty delivery_zones_for_map(delivery_zones)
  end

  private

  def formatted_location(location)
    I18n.with_locale(:en) { formatted_geocoder_location(location) }
  end
end
