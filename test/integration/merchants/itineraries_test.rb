require 'test_helper'

module Merchants
  class ItinerariesTest < ActionDispatch::IntegrationTest
    setup do
      @merchant = FactoryBot.create(:merchant, :with_geometry_point)
    end

    test 'should redirect the itinerary form without locale to its English version' do
      get "/merchants/#{@merchant.identifier}/itinerary/new"

      assert_redirected_to "/en/merchants/#{@merchant.identifier}/itinerary/new"
    end

    {
      'from the position of the browser' => { use_my_position: '1', latitude: '48.8566', longitude: '2.3522' },
      'from an address' => { my_address: 'Paris' }
    }.each do |description, itinerary|
      test "should compute the itinerary #{description}" do
        stub_osrm_success

        post_itinerary(itinerary)

        assert_response :ok
        assert_requested :get, %r{/route/v1/driving/2\.3522,48\.8566;}
      end
    end

    test 'should show the start identified from the position of the browser' do
      stub_osrm_success

      post_itinerary(use_my_position: '1', latitude: '48.8566', longitude: '2.3522')

      assert_select 'turbo-stream[action="update"][target="itinerary_position_status"] template',
                    text: 'Start identified: Bourg-La-Reine'
    end

    test 'should name the start of the map in the language of the visitor' do
      stub_osrm_success

      post_itinerary(my_address: 'Paris')

      assert_includes response.body, 'data-map--itinerary-start-label-value="Departure"'
    end

    test 'should escape the start identified by OSRM' do
      routing = {
        code: 'Ok',
        routes: [{ distance: 1200, duration: 600, legs: [], geometry: '' }],
        waypoints: [{ name: '<img src=x onerror=alert(1)>' }]
      }
      stub_request(:get, %r{router\.project-osrm\.org/route/v1/driving}).to_return_json(body: routing)

      post_itinerary(use_my_position: '1', latitude: '48.8566', longitude: '2.3522')

      assert_includes response.body, 'Start identified: &lt;img src=x onerror=alert(1)&gt;'
      assert_not_includes response.body, '<img src=x'
    end

    test 'should not show the start identified from an address' do
      stub_osrm_success

      post_itinerary(my_address: 'Paris')

      assert_select 'turbo-stream[target="itinerary_position_status"]', count: 0
    end

    test 'should not compute the itinerary without the position of the browser' do
      post_itinerary(use_my_position: '1', my_address: 'Paris')

      assert_select '.admonition-warning', text: I18n.t('merchants.itineraries.details.no_results', locale: :en)
      assert_not_requested :get, %r{/route/v1/driving/}
    end

    test 'should redirect to a navigation app from the position of the browser' do
      post_navigation_app(use_my_position: '1', latitude: '48.8566', longitude: '2.3522', app: 'mappy')

      assert_match %r{/recherche/48\.8566,2\.3522/}, response.location
    end

    test 'should detail the steps of the itinerary' do
      steps = [
        { maneuver: { type: 'turn', modifier: 'left' }, name: 'Main Street', distance: 1200 },
        { maneuver: { type: 'arrive', modifier: 'left' }, name: '', distance: 0 }
      ]
      routing = {
        code: 'Ok',
        routes: [{ distance: 1200, duration: 600, legs: [{ steps: steps }], geometry: '' }],
        waypoints: [{ name: 'Rue de Paris' }]
      }
      stub_request(:get, %r{router\.project-osrm\.org/route/v1/driving}).to_return_json(body: routing)

      post_itinerary(my_address: 'Paris', detailed_steps: '1')

      assert_select 'tr[data-controller="routings"]', count: 2
      assert_select 'tr td', text: 'Turn left onto Main Street'
      assert_includes response.body, 'Rue de Paris'
    end

    test 'should offer the itinerary of the site and of each navigation app' do
      get "/en/merchants/#{@merchant.identifier}/itinerary/new"

      assert_select 'input.tab', count: 2
      NavigationApp::NAMES.each_key do |app|
        assert_select %(button[name="itinerary[app]"][value="#{app}"][formtarget="_blank"])
      end
      assert_select 'a.btn[href^="geo:"]'
    end

    {
      'osmand' => 'https://osmand.net/map/?',
      'mappy' => 'https://fr.mappy.com/itineraire#/recherche/48.8566,2.3522/',
      'google_maps' => 'https://www.google.com/maps/dir/?'
    }.each do |app, url|
      test "should redirect to the itinerary of #{app} from the start address" do
        post_navigation_app(my_address: 'Paris', app: app)

        assert_response :redirect
        assert_match(/\A#{Regexp.escape(url)}/, response.location)
      end

      test "should filter the itinerary of #{app} out of the logs" do
        post_navigation_app(my_address: 'Paris', app: app)

        assert_equal '[FILTERED]', response.filtered_location
      end
    end

    test 'should not redirect to a navigation app without a start' do
      post_navigation_app(my_address: 'Atlantis', app: 'mappy')

      assert_redirected_to "/en/merchants/#{@merchant.to_param}/itinerary/new"
      assert_equal I18n.t('merchants.itineraries.details.no_results', locale: :en), flash[:alert]
    end

    test 'should compute the itinerary of the site for an unknown navigation app' do
      stub_osrm_success

      post_itinerary(my_address: 'Paris', app: 'waze')

      assert_response :ok
    end

    {
      'without parameters' => {},
      'with a text instead of its parameters' => { itinerary: 'Paris' },
      'with a list of addresses' => { itinerary: { my_address: ['Paris'] } }
    }.each do |description, params|
      test "should reject an itinerary #{description}" do
        post "/en/merchants/#{@merchant.identifier}/itinerary", params: params, as: :turbo_stream

        assert_response :bad_request
      end
    end

    test 'should neither display nor compute the itinerary of a deleted merchant' do
      @merchant.update!(deleted_at: 1.hour.ago)
      stub_osrm_success

      get "/en/merchants/#{@merchant.identifier}/itinerary/new"

      assert_response :not_found

      post_itinerary(my_address: 'Paris')

      assert_response :not_found
    end

    test 'should display the routing in debug mode' do
      stub_osrm_success

      post "/en/merchants/#{@merchant.identifier}/itinerary",
           params: { itinerary: { my_address: 'Paris' }, debug: 'true' }, as: :turbo_stream

      assert_select 'h3', text: 'Routing'
    end

    test 'should display the itinerary error' do
      stub_osrm_failure

      post_itinerary(my_address: 'Paris')

      assert_response :ok
    end

    test 'should display no result when OSRM returns NoRoute' do
      stub_request(:get, %r{router\.project-osrm\.org/route/v1/driving}).to_return_json(
        status: 200,
        body: { code: 'NoRoute', message: 'Route not found', routes: [], waypoints: nil }
      )

      post_itinerary(use_my_position: '1', latitude: '48.8566', longitude: '2.3522')

      assert_response :ok
      assert_select '.admonition-warning', text: I18n.t('merchants.itineraries.details.no_results', locale: :en)
      assert_select 'turbo-stream[action="replace"][target="map"]', count: 0
      assert_select 'turbo-stream[target="itinerary_position_status"]', count: 0
    end

    test 'should display no result when OSRM does not answer' do
      stub_request(:get, %r{router\.project-osrm\.org/route/v1/driving}).to_timeout

      post_itinerary(my_address: 'Paris')

      assert_response :ok
      assert_select '.admonition-warning', text: I18n.t('merchants.itineraries.details.no_results', locale: :en)
    end

    test 'should display no result when Nominatim does not answer' do
      stub_method(Geocoder, :search, ->(*) { raise Geocoder::LookupTimeout }) do
        post_itinerary(my_address: 'Paris')
      end

      assert_response :ok
      assert_select '.admonition-warning', text: I18n.t('merchants.itineraries.details.no_results', locale: :en)
    end

    test 'should compute the itinerary until the rate limit' do
      stub_osrm_success

      # The test cache store is a null store, so the count is stubbed.
      stub_method(Rails.cache, :increment, ->(*) { 10 }) { post_itinerary(my_address: 'Paris') }

      assert_response :ok
    end

    test 'should not count the viewed pages as itineraries' do
      stub_osrm_success
      counts = Hash.new(0)

      stub_method(Rails.cache, :increment, ->(_original, key, *) { counts[key] += 1 }) do
        11.times { get "/en/merchants/#{@merchant.identifier}/itinerary/new" }
        post_itinerary(my_address: 'Paris')
      end

      assert_response :ok
    end

    test 'should not compute the itinerary beyond the rate limit' do
      stub_osrm_success

      stub_method(Rails.cache, :increment, ->(*) { 11 }) { post_itinerary(my_address: 'Paris') }

      assert_response :too_many_requests
    end

    private

    def post_itinerary(itinerary)
      post "/en/merchants/#{@merchant.identifier}/itinerary", params: { itinerary: itinerary }, as: :turbo_stream
    end

    # The buttons of the navigation apps submit the form without Turbo.
    def post_navigation_app(itinerary)
      post "/en/merchants/#{@merchant.identifier}/itinerary", params: { itinerary: itinerary }
    end
  end
end
