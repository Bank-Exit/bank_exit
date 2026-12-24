require 'test_helper'

class AnalyticsRequestTest < ActiveSupport::TestCase
  {
    '/fr/map/12/48.85/2.35' => '/fr/map',
    '/en/map/5/-12.5/+7' => '/en/map',
    '/map/12' => '/map',
    '/fr/map' => '/fr/map',
    '/fr/map/embed' => '/fr/map/embed',
    '/fr/merchants/12' => '/fr/merchants/12'
  }.each do |path, recorded_path|
    test "should record #{path} as #{recorded_path}" do
      assert_equal recorded_path, build_request(path: path).path
    end
  end

  test 'should remove the map coordinates from the referrer' do
    request = build_request(referrer: 'https://example.com/fr/map/12/48.85/2.35?display=grid')

    assert_equal 'https://example.com/fr/map?display=grid', request.referrer
  end

  test 'should accept a request without referrer' do
    assert_nil build_request.referrer
  end

  private

  def build_request(path: '/', referrer: nil)
    env = Rack::MockRequest.env_for(path, 'HTTP_REFERER' => referrer)

    AnalyticsRequest.new(ActionDispatch::Request.new(env))
  end
end
