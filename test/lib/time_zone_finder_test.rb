require 'test_helper'

class TimeZoneFinderTest < ActiveSupport::TestCase
  # Country, latitude, longitude => time zone
  {
    ['FR', nil, nil] => 'Europe/Paris',
    ['fr', 48.85, 2.35] => 'Europe/Paris',
    ['ES', 40.42, -3.7] => 'Europe/Madrid',
    ['ES', 28.12, -15.43] => 'Atlantic/Canary',
    ['PT', 37.74, -25.67] => 'Atlantic/Azores',
    ['US', 40.71, -74.01] => 'America/New_York',
    ['US', 34.05, -118.24] => 'America/Los_Angeles',
    # Across the 180th meridian
    ['RU', 64.73, 177.5] => 'Asia/Anadyr'
  }.each do |(country, latitude, longitude), time_zone|
    test "should find the time zone #{time_zone} in #{country} at #{latitude}, #{longitude}" do
      assert_equal time_zone, TimeZoneFinder.call(country, latitude, longitude)
    end
  end

  test 'should not guess the time zone of a country with several ones without coordinates' do
    assert_nil TimeZoneFinder.call('US', nil, nil)
  end

  [nil, '', 'XX', 'France'].each do |country|
    test "should not find a time zone for the country #{country.inspect}" do
      assert_nil TimeZoneFinder.call(country, 48.85, 2.35)
    end
  end
end
