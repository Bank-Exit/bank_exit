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

  private

  def formatted_location(location)
    I18n.with_locale(:en) { formatted_geocoder_location(location) }
  end
end
