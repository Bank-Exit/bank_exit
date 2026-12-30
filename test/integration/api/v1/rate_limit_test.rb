require 'test_helper'

module API
  module V1
    class RateLimitTest < ActionDispatch::IntegrationTest
      include APITestHelper

      INDEX_PATH = '/en/api/v1/merchants'.freeze

      test 'should allow requests up to the limit and reject the next one' do
        token = FactoryBot.create(:api_token, :live)

        stub_method(Rails.cache, :increment, ->(*) { 100 }) do
          api_get INDEX_PATH, token: token
        end

        assert_response :ok

        stub_method(Rails.cache, :increment, ->(*) { 101 }) do
          api_get INDEX_PATH, token: token
        end

        assert_api_conform status: 429
        assert_api_error status: 429, title: 'Too Many Requests',
                         detail: 'Too many requests. Please try again later.'
      end

      test 'should count live tokens separately' do
        first_token = FactoryBot.create(:api_token, :live)
        second_token = FactoryBot.create(:api_token, :live)
        counts = Hash.new(0)
        increment = ->(_original, key, *) { counts[key] += 1 }

        stub_method(Rails.cache, :increment, increment) do
          2.times { api_get INDEX_PATH, token: first_token }
          api_get INDEX_PATH, token: second_token
        end

        assert_response :ok
        assert_equal [1, 2], counts.values.sort
      end

      test 'should use the IP for anonymous and expired tokens' do
        expired_token = FactoryBot.create(:api_token, :expired)
        keys = []
        increment = lambda do |_original, key, *|
          keys << key
          1
        end

        stub_method(Rails.cache, :increment, increment) do
          get INDEX_PATH, headers: { 'REMOTE_ADDR' => '192.0.2.1' }
          get INDEX_PATH, headers: {
            'REMOTE_ADDR' => '192.0.2.1',
            'Authorization' => "Bearer #{expired_token.token}"
          }
          get INDEX_PATH, headers: { 'REMOTE_ADDR' => '192.0.2.2' }
        end

        assert_equal 3, keys.length
        assert_equal 2, keys.uniq.length
      end

      test 'should rate limit anonymous requests before authentication' do
        stub_method(Rails.cache, :increment, ->(*) { 101 }) do
          get INDEX_PATH, headers: { 'REMOTE_ADDR' => '192.0.2.1' }
        end

        assert_response :too_many_requests
      end
    end
  end
end
