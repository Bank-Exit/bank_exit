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

      test 'show should accept the ATMs filter' do
        api_get SHOW_PATH, atms: true

        assert_api_conform status: 200
      end
    end
  end
end
