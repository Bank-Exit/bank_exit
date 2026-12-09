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
      'from the IP location' => { use_my_ip: '1' },
      'from an address' => { my_address: 'Paris' }
    }.each do |description, itinerary|
      test "should compute the itinerary #{description}" do
        stub_osrm_success

        post_itinerary(itinerary)

        assert_response :ok
      end
    end

    test 'should display the itinerary error' do
      stub_osrm_failure

      post_itinerary(use_my_ip: '1')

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
