require 'test_helper'

module API
  module V1
    class StatisticsTest < ActionDispatch::IntegrationTest
      include APITestHelper

      SHOW_PATH = '/en/api/v1/statistics'.freeze

      setup do
        FactoryBot.create(:merchant_sync, :success)
        FactoryBot.create(:merchant, :bitcoin)
        FactoryBot.create(:merchant, :monero)
        FactoryBot.create(:merchant, :june, category: :restaurant)
      end

      test 'show should require a live token' do
        assert_api_unauthorized SHOW_PATH
        assert_api_forbidden SHOW_PATH
      end

      test 'show should return the statistics' do
        api_get SHOW_PATH

        assert_api_conform status: 200
      end

      test 'show should leave the merchants without country out of the countries' do
        FactoryBot.create(:merchant, :monero, country: nil)

        api_get SHOW_PATH

        assert_api_conform status: 200
        assert_not_includes json.dig('data', 'merchants', 'by_countries', 'monero').pluck('iso'), nil
      end

      test 'show should give the end of the last synchronization rather than the one of a cleanup' do
        merchant_sync = FactoryBot.create(:merchant_sync, :success_with_error, ended_at: 2.hours.ago)
        FactoryBot.create(:merchant_sync, :success, mode: :clear, ended_at: 1.hour.ago)

        api_get SHOW_PATH

        assert_equal merchant_sync.ended_at.iso8601, json.dig('data', 'merchants', 'last_update')
      end

      test 'show should accept the ATMs filter' do
        api_get SHOW_PATH, atms: true

        assert_api_conform status: 200
      end
    end
  end
end
