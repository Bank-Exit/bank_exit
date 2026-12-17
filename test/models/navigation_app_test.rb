require 'test_helper'

class NavigationAppTest < ActiveSupport::TestCase
  START = [3.3, 4.4].freeze
  FINISH = [1.1, 2.2].freeze

  {
    'osmand' => 'https://osmand.net/map/?finish=1.1%2C2.2&profile=car&start=3.3%2C4.4',
    'mappy' => 'https://fr.mappy.com/itineraire#/recherche/3.3,4.4/1.1,2.2',
    'google_maps' => 'https://www.google.com/maps/dir/?api=1&destination=1.1%2C2.2&origin=3.3%2C4.4&travelmode=driving'
  }.each do |app, url|
    test "should drive from the start to the finish in #{app}" do
      assert_equal url, NavigationApp.itinerary_url(app, START, FINISH)
    end
  end

  test 'should reject an unknown navigation app' do
    assert_raises(ArgumentError) { NavigationApp.itinerary_url('waze', START, FINISH) }
  end

  test 'should know the URL of each navigation app of the itineraries' do
    Merchants::ItinerariesController::NAVIGATION_APPS.each_key do |app|
      assert_match %r{\Ahttps://}, NavigationApp.itinerary_url(app, START, FINISH)
    end
  end
end
