require 'test_helper'

module API
  module V1
    class MerchantsTest < ActionDispatch::IntegrationTest
      include APITestHelper

      INDEX_PATH = '/en/api/v1/merchants'.freeze

      setup do
        @merchant = FactoryBot.create(:merchant)
        @show_path = "#{INDEX_PATH}/#{@merchant.identifier}"
      end

      test 'should require a live token to list the merchants' do
        assert_api_unauthorized INDEX_PATH
        assert_api_forbidden INDEX_PATH
      end

      test 'should ignore a token given in the URL' do
        token = FactoryBot.create(:api_token, :live)

        get INDEX_PATH, params: { token: token.token }

        assert_response :unauthorized
      end

      test 'should list the merchants' do
        api_get INDEX_PATH

        assert_api_conform status: 200
        assert_equal %w[merchants], json['data'].pluck('type')
        assert_equal(
          { 'current_page' => 1, 'total_pages' => 1, 'per_page' => Pagy::OPTIONS[:limit], 'items_count' => 1 },
          json['meta']
        )
      end

      test 'should link the other pages of the merchants' do
        FactoryBot.create_list(:merchant, 2)

        api_get INDEX_PATH, page: 2, per: 1

        assert_api_conform status: 200
        assert_equal %w[first last next previous], json['links'].keys.sort
      end

      test 'should accept every documented filter' do
        api_get INDEX_PATH,
                query: 'Merchant', coins: %w[monero bitcoin], category: 'bakery',
                country: 'FR', continent: 'EU', no_kyc: true, with_atms: true,
                with_comments: true, page: 1, per: 10

        assert_api_conform status: 200
      end

      test 'should combine the filters' do
        matching = FactoryBot.create(:merchant, :monero, ask_kyc: false)
        FactoryBot.create(:merchant, :monero, ask_kyc: true)
        FactoryBot.create(:merchant, :bitcoin, ask_kyc: false)

        api_get INDEX_PATH, coins: %w[monero], country: 'FR', no_kyc: true

        assert_equal [matching.identifier], json['data'].pluck('id')
      end

      test 'should only include the ATMs when with_atms is true' do
        atm = FactoryBot.create(:merchant, category: 'atm')

        api_get INDEX_PATH

        assert_equal [@merchant.identifier], json['data'].pluck('id')

        api_get INDEX_PATH, with_atms: false

        assert_equal [@merchant.identifier], json['data'].pluck('id')

        api_get INDEX_PATH, with_atms: true

        assert_equal [@merchant.identifier, atm.identifier].sort, json['data'].pluck('id').sort
      end

      test 'should require a live token to show a merchant' do
        assert_api_unauthorized @show_path
        assert_api_forbidden @show_path
      end

      test 'should return the merchant' do
        api_get @show_path

        assert_api_conform status: 200
        assert_equal @merchant.identifier, json.dig('data', 'id')
        assert_equal @merchant.identifier, json.dig('data', 'attributes', 'id')
        assert_not_includes json.dig('data', 'attributes'), 'comments'
        assert_includes json['links'], 'self'
      end

      test 'should return the description in the locale of the request' do
        @merchant.update!(description_en: 'Fresh bread', description_fr: 'Pain frais')

        api_get @show_path

        assert_api_conform status: 200
        assert_equal 'Fresh bread', json.dig('data', 'attributes', 'description')

        api_get @show_path.sub('/en/', '/fr/')

        assert_api_conform status: 200
        assert_equal 'Pain frais', json.dig('data', 'attributes', 'description')
      end

      test 'should fall back on the English description' do
        @merchant.update!(description_en: 'Fresh bread')

        api_get @show_path.sub('/en/', '/fr/')

        assert_api_conform status: 200
        assert_equal 'Fresh bread', json.dig('data', 'attributes', 'description')
      end

      test 'should return the name in the locale of the request' do
        @merchant.update!(name_en: 'Fresh bread', name_fr: 'Pain frais')

        api_get @show_path

        assert_api_conform status: 200
        assert_equal 'Fresh bread', json.dig('data', 'attributes', 'name')

        api_get @show_path.sub('/en/', '/fr/')

        assert_api_conform status: 200
        assert_equal 'Pain frais', json.dig('data', 'attributes', 'name')
      end

      test 'should fall back on the English name' do
        @merchant.update!(name_en: 'Fresh bread')

        api_get @show_path.sub('/en/', '/fr/')

        assert_api_conform status: 200
        assert_equal 'Fresh bread', json.dig('data', 'attributes', 'name')
      end

      test 'should return a way merchant by its public identifier' do
        FactoryBot.create(:merchant, identifier: '123', original_identifier: 'way/123')

        api_get "#{INDEX_PATH}/123~"

        assert_api_conform status: 200
        assert_equal '123~', json.dig('data', 'id')
        assert_equal '123~', json.dig('data', 'attributes', 'id')
      end

      test 'should return the node for an ambiguous legacy identifier' do
        %w[node way].each do |type|
          FactoryBot.create(
            :merchant, identifier: '123', original_identifier: "#{type}/123", name: "#{type} shop"
          )
        end

        api_get "#{INDEX_PATH}/123"

        assert_api_conform status: 200
        assert_equal 'node shop', json.dig('data', 'attributes', 'name')
      end

      test 'should only include the filled social contacts' do
        contacts = { 'signal' => '+33612345678', 'odysee' => 'https://odysee.com/@foobar' }
        @merchant.update!(contacts.transform_keys { "contact_#{it}" })

        api_get @show_path

        assert_api_conform status: 200
        assert_equal contacts, json.dig('data', 'attributes', 'social_contacts')
      end

      test 'should accept a merchant without optional values' do
        @merchant.update!(
          name: nil, category: nil, house_number: nil, street: nil,
          postcode: nil, city: nil, country: nil
        )

        api_get @show_path

        assert_api_conform status: 200
      end

      test 'should include the comments of the merchant when with_comments is true' do
        FactoryBot.create(:comment, commentable: @merchant)

        api_get @show_path, with_comments: true

        assert_api_conform status: 200
        assert_equal 1, json.dig('data', 'attributes', 'comments').size
      end

      test 'should not return a soft deleted merchant' do
        @merchant.update!(deleted_at: 1.hour.ago)

        api_get @show_path

        assert_api_conform status: 404
        assert_api_error status: 404, title: 'Not Found',
                         detail: I18n.t('exceptions.merchant.not_found', locale: :en)
      end

      test 'should return an error when the merchant does not exist' do
        api_get "#{INDEX_PATH}/unknown"

        assert_api_conform status: 404
        assert_api_error status: 404, title: 'Not Found',
                         detail: I18n.t('exceptions.merchant.not_found', locale: :en)
      end

      test 'should cache the filtered ids separately for each locale' do
        with_memory_cache do
          french = FactoryBot.create(:merchant, description_fr: 'boulangerie', description_en: 'bread')
          english = FactoryBot.create(:merchant, description_fr: 'pain', description_en: 'boulangerie')

          api_get INDEX_PATH.sub('/en/', '/fr/'), query: 'boulangerie'

          assert_equal [french.identifier, english.identifier].sort, json['data'].pluck('id').sort

          api_get INDEX_PATH, query: 'boulangerie'

          assert_equal [english.identifier], json['data'].pluck('id')
        end
      end

      private

      def with_memory_cache
        original_cache = Rails.cache
        Rails.cache = ActiveSupport::Cache::MemoryStore.new
        yield
      ensure
        Rails.cache = original_cache
      end
    end
  end
end
