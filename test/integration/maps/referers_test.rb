require 'test_helper'

module Maps
  class ReferersTest < ActionDispatch::IntegrationTest
    test 'should remember an URL of the website' do
      url = 'http://www.example.com/en/maps/12/48.85/2.35?coin=monero'

      patch '/maps/referer', params: { map_referer_url: url }

      assert_response :ok
      assert_equal url, session[:map_referer_url]
    end

    {
      'a missing URL' => nil,
      'a javascript URL' => 'javascript:alert(1)',
      'an external URL' => 'https://evil.test/en/maps',
      'a protocol-relative URL' => '//evil.test/en/maps',
      'an invalid URL' => 'http://exa mple.com'
    }.each do |description, url|
      test "should not remember #{description}" do
        patch '/maps/referer', params: { map_referer_url: url }.compact

        assert_response :ok
        assert_nil session[:map_referer_url]
      end
    end
  end
end
