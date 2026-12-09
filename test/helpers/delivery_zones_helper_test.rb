require 'test_helper'

class DeliveryZonesHelperTest < ActionView::TestCase
  include AddressesHelper

  # Geocoder results define their attributes lazily, so use a value
  # object with the same interface instead of a real result.
  Location = Data.define(:city, :region, :country_code, :data) do
    def initialize(city: 'Lyon', region: 'ARA', country_code: 'FR', data: { 'continentCode' => 'EU' })
      super
    end
  end

  test 'should format a French location' do
    assert_equal 'Lyon, Auvergne-Rhône-Alpes, 🇫🇷 France, Europe', formatted_location(Location.new)
  end

  test 'should format a foreign location' do
    location = Location.new(city: 'Berlin', region: 'Berlin', country_code: 'DE')

    assert_equal 'Berlin, Berlin, 🇩🇪 Germany, Europe', formatted_location(location)
  end

  test 'should format a location without city' do
    assert_equal 'Auvergne-Rhône-Alpes, 🇫🇷 France, Europe', formatted_location(Location.new(city: nil))
  end

  private

  def formatted_location(location)
    I18n.with_locale(:en) { formatted_geocoder_location(location) }
  end
end
