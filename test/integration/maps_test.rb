require 'test_helper'

class MapsTest < ActionDispatch::IntegrationTest
  test 'should serve the short URL of the map without redirection' do
    get '/en/map'

    assert_response :ok
    assert_select '#map[data-map-zoom-value="5"][data-map-latitude-value="45.7831"][data-map-longitude-value="3.0824"]'
    assert_select '#merchants_filter[action="/en/map/5/45.7831/3.0824"]'
  end

  test 'should display the same coins grid as the home page' do
    get '/en/map'

    assert_select 'img[src*="logo-monero"]', minimum: 1
    assert_select '#ln-variants.avatar-group img', count: 3
    assert_select '#ln-variants img[src*="logo-lightning_companion_app"]', count: 1
  end

  test 'should center the maps on the position of the settings' do
    Setting.current.update!(map_zoom: 9, map_latitude: -12.5, map_longitude: 40.25)

    get '/en/map'

    assert_select '#map[data-map-zoom-value="9"][data-map-latitude-value="-12.5"][data-map-longitude-value="40.25"]'

    get '/en/map/embed', params: { zoom: 3 }

    assert_select '#map[data-map--embed-zoom-value="3"][data-map--embed-latitude-value="-12.5"]'
  end

  test 'should center on the merchants of the given country rather than on the visitor' do
    Setting.current.update!(map_view: 'visitor')

    get '/en/map', params: { country: 'IT' }

    assert_select '#map[data-map-default-view-value="merchants"]'
  end

  test 'should keep the filters on the short URL of the map' do
    get '/en/map', params: { coins: ['monero'] }

    assert_response :ok
    assert_select 'a[href="/en/map/5/45.7831/3.0824"]'
  end

  test 'should serve the markers of the filtered merchants' do
    merchant = FactoryBot.create(
      :merchant, :monero, identifier: '123', original_identifier: 'way/123', latitude: 1.5, longitude: 2.5
    )
    FactoryBot.create(:merchant, :bitcoin)

    get '/en/map/fetch_markers', params: { coins: ['monero'] }

    assert_response :ok
    assert_equal [{
      'icon' => merchant.icon,
      'latitude' => 1.5,
      'longitude' => 2.5,
      'coins' => ['monero'],
      'popup_path' => '/en/merchants/123~/popup'
    }], response.parsed_body
  end

  test 'should show the end of the last synchronization rather than the one of a cleanup' do
    merchant_sync = FactoryBot.create(:merchant_sync, :success_with_error, ended_at: 2.days.ago)
    FactoryBot.create(:merchant_sync, :success, mode: :clear, ended_at: 1.day.ago)

    get '/en/map'

    updated_at = I18n.l(merchant_sync.ended_at, locale: :en)

    assert_select '#merchants_filters p',
                  text: I18n.t('maps.dropdown_map_actions.last_updated_at', last_updated_at: updated_at, locale: :en)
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

  test 'should not let Turbo cache the map changed by the filters' do
    get '/en/map'

    assert_select 'meta[name="turbo-cache-control"]', count: 1
    assert_select 'meta[name="turbo-cache-control"][content="no-cache"]'
  end

  test 'should use the short URL of each locale as alternate' do
    get '/en/map/8/10/10'

    I18n.available_locales.each do |locale|
      url = public_send("maps_#{locale}_url")

      assert_select %(head link[rel="alternate"][hreflang="#{locale}"][href="#{url}"])
    end
  end

  I18n.available_locales.each do |locale|
    test "should use the #{locale} PWA screenshot as large sharing image" do
      get "/#{locale}/map"

      assert_path_exists Rails.public_path.join("pwa/screenshot-wide-#{locale}.jpg")
      assert_select 'meta[property="og:image"]', count: 1
      assert_select %(meta[property="og:image"][content="#{screenshot_url(locale)}"])
      assert_select 'meta[property="og:image:width"][content="1920"]'
      assert_select 'meta[property="og:image:height"][content="1080"]'
    end

    test "should use the #{locale} PWA screenshot as large Twitter image" do
      get "/#{locale}/map"

      assert_select %(meta[name="twitter:image"][content="#{screenshot_url(locale)}"])
      assert_select 'meta[name="twitter:card"][content="summary_large_image"]'
    end
  end

  test 'should describe the map in each locale without truncation' do
    descriptions = I18n.available_locales.map do |locale|
      get "/#{locale}/map"

      description = css_select('meta[name="description"]').sole['content']

      assert_equal I18n.t('maps.index.description', locale: locale), description
      assert_includes description, 'Monero'

      description
    end

    assert_equal descriptions.uniq, descriptions
  end

  test 'should target the Monero Map keywords in each locale' do
    I18n.available_locales.each do |locale|
      get "/#{locale}/map"

      title = I18n.t('maps.index.title', locale: locale)

      assert_operator title, :start_with?, 'Monero Map'
      assert_operator css_select('head title').text, :start_with?, "#{title} | "
      assert_equal(['Monero Map'], css_select('h1').map { it.text.squish })
    end
  end

  test 'should count the merchants of each coin in the filters bar' do
    FactoryBot.create_list(:merchant, 2, :monero)
    FactoryBot.create(:merchant, :lightning)

    get '/en/map'

    chips = css_select('#coins_filter label').map { it.text.squish }

    assert_equal ['Monero 2', 'Bitcoin 1', 'June 0'], chips
    assert_select '#coins_filter input[checked]', count: 0
  end

  test 'should keep the other filters when changing the coins' do
    get '/en/map/8/10/10', params: {
      coins: %w[monero gold unknown], search: 'bar', country: 'FR', no_kyc: '1', category: ''
    }

    assert_select '#coins_filter[action="/en/map/8/10/10"]' do
      assert_select 'input[type="checkbox"][checked]', count: 1
      assert_select 'input[type="checkbox"][value="monero"][checked]'

      hidden_fields = css_select('#coins_filter input[type="hidden"]').to_h { [it['name'], it['value']] }

      assert_equal({ 'coins[]' => 'gold', 'search' => 'bar', 'country' => 'FR', 'no_kyc' => '1' }, hidden_fields)
    end
  end

  test 'should keep the ATMs when changing the coins' do
    get '/en/map', params: { include_atms: '1' }, as: :turbo_stream

    assert_response :ok
    assert_select '#coins_filter input[type="hidden"][name="include_atms"][value="1"]'
  end

  test 'should show and keep the ATMs on the initial HTML request' do
    atm = FactoryBot.create(:merchant, category: 'atm')

    get '/en/map', params: { include_atms: '1' }

    assert_response :ok
    assert_select '#merchants_filter input[name="include_atms"][checked]'
    assert_select '#coins_filter input[type="hidden"][name="include_atms"][value="1"]'
    assert_select "#map_results a[href=\"/en/merchants/#{atm.to_param}\"]"
  end

  test 'should link to the Monero merchants of each country' do
    FactoryBot.create(:merchant, :monero, country: 'IT')
    FactoryBot.create_list(:merchant, 2, :monero, country: 'FR')
    FactoryBot.create(:merchant, :bitcoin, country: 'DE')
    FactoryBot.create(:merchant, :monero, country: nil)

    get '/en/map'

    links = css_select('nav[aria-labelledby="monero-countries"] a').pluck('href')

    assert_equal [maps_en_path(country: 'FR', coins: ['monero']),
                  maps_en_path(country: 'IT', coins: ['monero'])], links
  end

  test 'should fit the map to the given country unless coordinates are given' do
    get '/en/map', params: { country: 'AR' }

    assert_select '#map[data-map-fit-bounds-value="true"]'

    ['/en/map', '/en/map/8/10/10?country=AR'].each do |path|
      get path

      assert_select '#map[data-map-fit-bounds-value="false"]'
    end
  end

  test 'should show the options without LN and without KYC with their icon' do
    get '/en/map', params: { onchain_only: '1', no_kyc: '1' }

    assert_select '#map_results img[src*="logo-lightning"]', count: 1
    assert_select '#map_results .kyc-badge-2xs', count: 1
  end

  test 'should only serve the markers of the merchants open now' do
    merchant = FactoryBot.create(:merchant, country: 'FR', opening_hours: '24/7')
    FactoryBot.create(:merchant, country: 'FR', opening_hours: 'Mo-Su off')

    get '/en/map/fetch_markers', params: { open_now: '1' }

    assert_equal ["/en/merchants/#{merchant.identifier}/popup"], response.parsed_body.pluck('popup_path')
  end

  {
    delivery: [{ delivery: true }, { delivery: false }],
    no_kyc: [{ ask_kyc: false }, { ask_kyc: true }],
    onchain_only: [{ monero: true }, { lightning: true }]
  }.each do |filter, (matching, other)|
    test "should only filter the markers by #{filter} when its box is checked" do
      merchant = FactoryBot.create(:merchant, matching)
      FactoryBot.create(:merchant, other)

      get '/en/map/fetch_markers', params: { filter => '1' }

      assert_equal ["/en/merchants/#{merchant.identifier}/popup"], response.parsed_body.pluck('popup_path')

      get '/en/map/fetch_markers', params: { filter => '0' }

      assert_equal 2, response.parsed_body.size
    end
  end

  test 'should show and keep the filter of the merchants open now' do
    get '/en/map', params: { open_now: '1' }

    assert_select '#merchants_filter input[name="open_now"][checked]'
    assert_select '#map_results .badge', text: /Open now/
    assert_select '#coins_filter input[type="hidden"][name="open_now"][value="1"]'
  end

  test 'should only list the recently added merchants with their badge' do
    recent = FactoryBot.create(:merchant, name: 'Recent', created_at: 1.day.ago)
    old = FactoryBot.create(:merchant, name: 'Old', created_at: 2.months.ago)

    get '/en/map', params: { recently_added: '1', display: 'grid' }

    assert_select %(a[href="/en/merchants/#{recent.to_param}"] p), text: /New/
    assert_select %(a[href="/en/merchants/#{old.to_param}"]), count: 0
  end

  test 'should ignore the filters set to all by the old URLs' do
    get '/en/map', params: { category: 'all', continent: 'all', country: 'all' }

    assert_response :ok
    assert_select '#map_results p.badge', count: 0
  end

  test 'should show and keep the filter of the recently added merchants' do
    get '/en/map', params: { recently_added: '1' }

    assert_select '#merchants_filter input[name="recently_added"][checked]'
    assert_select '#map_results .badge', text: /Recently added/
    assert_select '#coins_filter input[type="hidden"][name="recently_added"][value="1"]'
  end

  test 'should offer to show the position of the visitor on the map' do
    get '/en/map'

    strings = JSON.parse(css_select('#map').sole['data-map-locate-strings-value'])

    assert_equal 'Show my position', strings['title']
    assert_equal 'You are within {distance} {unit} of this point', strings['popup']
    assert_equal 'meters', strings['metersUnit']
  end

  test 'should label the radius of the merchants near the visitor' do
    get '/en/map'

    assert_select '#map[data-map-nearby-radius-label-value="{distance} radius"]'
  end

  test 'should prepare the message shown when the access to the position is denied' do
    get '/en/map'

    assert_select '#map template[data-map-target="locateDenied"]'
    assert_includes response.body, 'Access to your position is blocked.'
  end

  test 'should prepare the message shown when the position cannot be found' do
    get '/en/map'

    assert_select '#map template[data-map-target="locateUnavailable"]'
    assert_includes response.body, 'Your position could not be found.'
  end

  test 'should offer to choose the view of the map when it loads' do
    get '/en/map'

    views = css_select('[role="radiogroup"][aria-label="Map view on load"]').sole
    labels = views.css('label').map { it.text.squish }
    hints = views.css('label').pluck('data-tip')

    assert_equal ['Businesses', 'My position', 'Fixed'], labels
    assert_equal ['Center the map on the businesses when it loads',
                  'Center the map on my position when it loads',
                  "Don't move or zoom the map when it loads"], hints
  end

  test 'should prepare the badge of the merchants near the visitor' do
    get '/en/map'

    assert_select '.map-layout[data-controller~="map--nearby"] template[data-map--nearby-target="badge"]'
    assert_includes response.body, '{distance} from you'
  end

  %w[grid table].each do |display|
    test "should give the position of the merchants of the #{display} to locate them" do
      FactoryBot.create(:merchant, latitude: 48.86, longitude: 2.35)

      get '/en/map', params: { display: display }

      assert_select '[data-map--nearby-target="merchant"][data-latitude="48.86"][data-longitude="2.35"]' do
        assert_select '[data-nearby-slot]'
      end
    end
  end

  test 'should only offer to clear the filters when there are some' do
    get '/en/map'

    assert_select '#merchants_filters a[aria-label="Clear search query"]', count: 0

    get '/en/map', params: { country: 'FR' }

    assert_select '#merchants_filters a[aria-label="Clear search query"][href="/en/map/5/45.7831/3.0824"]'
  end

  test 'should export the filtered merchants from the menu of the map' do
    FactoryBot.create(:merchant, :monero)

    get '/en/map', params: { coins: ['monero'] }

    assert_select '#map_popover form[action="/en/map/merchants.gpx?coins%5B%5D=monero"] #download_merchants'

    get '/en/map', params: { coins: ['june'] }

    assert_select '#map_popover'
    assert_select '#download_merchants', count: 0
  end

  {
    '/map/8' => { zoom: 8, lat: 45.7831, lon: 3.0824 },
    '/map/8/1234' => { zoom: 8, lat: 45.7831, lon: 3.0824 },
    '/en/map/8' => { zoom: 8, lat: 45.7831, lon: 3.0824 },
    '/en/map/8/1234' => { zoom: 8, lat: 45.7831, lon: 3.0824 }
  }.each do |path, position|
    test "should complete the position of #{path} with the default one" do
      get path

      assert_redirected_to pretty_map_en_path(**position)
    end
  end

  test 'should display the map at a position without locale' do
    get '/map/6/23.45/-78.90'

    assert_response :ok
  end

  test 'should replace out-of-range coordinates with the settings' do
    Setting.current.update!(map_zoom: 9, map_latitude: 45.5, map_longitude: 3.5)

    get '/en/map/1/91/181'

    assert_response :ok
    assert_select '#map[data-map-zoom-value="9"][data-map-latitude-value="45.5"][data-map-longitude-value="3.5"]'
  end

  {
    'a one-digit zoom' => '/map/5/23.456/54.321',
    'a two-digit zoom' => '/map/15/23.456/54.321',
    'a negative latitude' => '/map/17/-23.456/54.321',
    'a negative latitude and longitude' => '/map/17/-23.456/-54.321',
    'an integer latitude and longitude' => '/map/17/-23/-54'
  }.each do |format, path|
    test "should display the map at a position with #{format}" do
      get path

      assert_response :ok
    end
  end

  test 'should display the map with search options' do
    get '/en/map/6/23.45/-78.90', params: { map: { search: 'bar', category: 'fast_food', coins: %w[bitcoin monero] } }

    assert_response :ok
  end

  {
    'a logo and a banner' => %i[with_logo with_banner],
    'a logo only' => %i[with_logo],
    'a banner only' => %i[with_banner],
    'neither logo nor banner' => []
  }.each do |description, traits|
    test "should display the card of a merchant with #{description}" do
      FactoryBot.create(:merchant, :monero, *traits)

      get '/en/map/6/23.45/-78.90', params: { display: :grid }

      assert_select 'a.card', count: 1 do
        assert_select 'figure img', count: traits.include?(:with_banner) ? 1 : 0
        assert_select 'header img', count: traits.include?(:with_logo) ? 1 : 0
      end
    end
  end

  {
    'a full page' => { 'Accept' => 'text/html' },
    # e.g. curl, crawlers and link previews, which get the HTML page.
    'any format' => { 'Accept' => '*/*' }
  }.each do |description, headers|
    test "should load the layout data when requesting #{description}" do
      calls = count_calls(Contact, :all) { get '/en/map/6/23.45/-78.90', headers: headers }

      assert_response :ok
      assert_operator calls, :>, 0
    end
  end

  {
    'a Turbo Stream' => { 'Accept' => 'text/vnd.turbo-stream.html' },
    'a Turbo Frame' => { 'Accept' => 'text/html', 'Turbo-Frame' => 'merchants' }
  }.each do |description, headers|
    test "should not load the layout data when requesting #{description}" do
      assert_equal 0, count_calls(Contact, :all) { get '/en/map/6/23.45/-78.90', headers: headers }
    end
  end

  test 'should remember the map URL without its blank params' do
    get '/en/map/6/23.45/-78.90?search=&country=IT'

    assert session[:map_referer_url].end_with?('/en/map/6/23.45/-78.90?country=IT')
  end

  test 'should forget the map URL when it is too long for the session cookie' do
    get '/en/map/6/23.45/-78.90?country=IT'
    get '/en/map/6/23.45/-78.90', params: { search: 'a' * 4000 }

    assert_response :ok
    assert_nil session[:map_referer_url]
  end

  test 'should label the filters' do
    get '/en/map/5/45.7831/3.0824'

    {
      'input[name="search"]' => 'Search',
      'select[name="country"]' => 'Country',
      'select[name="continent"]' => 'Continent',
      'select[name="category"]' => 'Category'
    }.each do |selector, name|
      id = css_select("#merchants_filter #{selector}").sole['id']

      assert_equal name, css_select("#merchants_filter label[for='#{id}']").sole.text.squish
    end
  end

  private

  def screenshot_url(locale)
    "http://www.example.com/pwa/screenshot-wide-#{locale}.jpg"
  end
end
