require 'test_helper'

class MapsTest < ActionDispatch::IntegrationTest
  test 'should serve the short URL of the map without redirection' do
    get '/en/map'

    assert_response :ok
    assert_select '#map[data-map-zoom-value="5"][data-map-latitude-value="45.7831"][data-map-longitude-value="3.0824"]'
    assert_select '#merchants_filter[action="/en/map/5/45.7831/3.0824"]'
  end

  test 'should keep the filters on the short URL of the map' do
    get '/en/map', params: { coins: ['monero'] }

    assert_response :ok
    assert_select 'a[href="/en/map/5/45.7831/3.0824"]'
  end

  test 'should redirect the map without locale to its localized short URL' do
    get '/map', params: { country: 'IT' }

    assert_redirected_to '/en/map?country=IT'
  end

  test 'should use the short URL as canonical for any coordinates and filters' do
    ['/en/map', '/en/map?coins[]=monero', '/en/map/8/10/10'].each do |path|
      get path

      assert_select 'link[rel="canonical"]' do |links|
        assert_equal [maps_en_url], links.pluck('href')
      end
      assert_select %(meta[property="og:url"][content="#{maps_en_url}"])
    end
  end

  test 'should use the short URL of each locale as alternate' do
    get '/en/map/8/10/10'

    I18n.available_locales.each do |locale|
      url = public_send("maps_#{locale}_url")

      assert_select %(head link[rel="alternate"][hreflang="#{locale}"][href="#{url}"])
    end
  end
end
