require 'test_helper'

class SafeGeocoderTest < ActiveSupport::TestCase
  NOMINATIM = %r{nominatim\.openstreetmap\.org/search}

  test 'should return the places found by the geocoder' do
    assert_equal ['Paris'], SafeGeocoder.search('Paris').map(&:city)
  end

  {
    'does not answer' => ->(request) { request.to_timeout },
    'refuses the connection' => ->(request) { request.to_raise(Errno::ECONNREFUSED) },
    'refuses too many requests' => ->(request) { request.to_return(status: 429) },
    'is unavailable' => ->(request) { request.to_return(status: 503) },
    'answers with an error page' => ->(request) { request.to_return(status: 502, body: '<html></html>') }
  }.each do |failure, answer|
    test "should find no place when the service #{failure}" do
      answer.call(stub_request(:get, NOMINATIM))

      assert_empty SafeGeocoder.search('Paris', lookup: :nominatim)
    end

    # Needed by {GeocodeJob} to try again.
    test "should let Geocoder raise an error when the service #{failure}" do
      answer.call(stub_request(:get, NOMINATIM))

      assert_raises(*SafeGeocoder::ERRORS) { Geocoder.search('Paris', lookup: :nominatim) }
    end
  end
end
