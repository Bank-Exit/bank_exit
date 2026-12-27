require 'test_helper'

module Maps
  class EmbedsTest < ActionDispatch::IntegrationTest
    test 'should use the settings when the URL gives no option' do
      Setting.current.update!(embed_fit_bounds: true, embed_country: 'FR')

      get '/en/map/embed'

      assert_select '#map[data-map--embed-fit-bounds-value="true"]'
      assert_select '#map[data-map--embed-default-filters-value="country=FR"]'
    end

    test 'should prefer the options of the URL to the settings' do
      Setting.current.update!(embed_fit_bounds: true, embed_continent: 'EU')

      get '/en/map/embed', params: { fitBounds: 'false', country: 'US' }

      assert_select '#map[data-map--embed-fit-bounds-value="false"]'
      assert_select '#map[data-map--embed-default-filters-value=""]'
    end

    test 'should allow the map to be embedded by external sites' do
      get '/en/map/embed'

      assert_response :ok
      assert_includes response.headers['Content-Security-Policy'], 'frame-ancestors *'
      assert_nil response.headers['X-Frame-Options']
    end
  end
end
