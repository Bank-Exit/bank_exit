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

    test 'should not compute the itinerary without the position of the browser' do
      post_itinerary(use_my_position: '1', my_address: 'Paris')

      assert_select '.alert-warning', text: I18n.t('merchants.itineraries.details.no_results', locale: :en)
      assert_not_requested :get, %r{/route/v1/driving/}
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

    test 'should compute the itinerary until the rate limit' do
      stub_osrm_success

      # The test cache store is a null store, so the count is stubbed.
      stub_method(Rails.cache, :increment, ->(*) { 10 }) { post_itinerary(my_address: 'Paris') }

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
  end
end
