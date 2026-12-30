require 'test_helper'

module API
  module V1
    class DirectoriesTest < ActionDispatch::IntegrationTest
      include APITestHelper

      INDEX_PATH = '/en/api/v1/directory'.freeze

      setup do
        @directory = FactoryBot.create(:directory)
        @show_path = "#{INDEX_PATH}/#{@directory.id}"
      end

      test 'should require a live token to list the directories' do
        assert_api_unauthorized INDEX_PATH
        assert_api_forbidden INDEX_PATH
      end

      test 'should list the directories' do
        api_get INDEX_PATH

        assert_api_conform status: 200
        assert_equal %w[directory], json['data'].pluck('type')
        assert_equal(
          { 'current_page' => 1, 'total_pages' => 1, 'per_page' => Pagy::OPTIONS[:limit], 'items_count' => 1 },
          json['meta']
        )
      end

      test 'should link the other pages of the directories' do
        FactoryBot.create_list(:directory, 2)

        api_get INDEX_PATH, page: 2, per: 1

        assert_api_conform status: 200
        assert_equal %w[first last next previous], json['links'].keys.sort
      end

      test 'should accept every documented filter' do
        # `world` wins over the other zones, so nothing is geocoded
        api_get INDEX_PATH,
                query: 'Title', coins: %w[monero bitcoin], category: 'food',
                city: 'Paris', department: 'FR-75', region: 'FR-IDF',
                country: 'FR', continent: 'EU', world: true,
                with_comments: true, page: 1, per: 10

        assert_api_conform status: 200
      end

      test 'should filter the directories by the requested country' do
        japan = FactoryBot.create(:directory)
        FactoryBot.create(:delivery_zone, :country_japan, deliverable: japan)

        api_get INDEX_PATH, country: 'JP'

        assert_api_conform status: 200
        assert_equal [japan.id], json['data'].pluck('id')
      end

      test 'should require a live token to show a directory' do
        assert_api_unauthorized @show_path
        assert_api_forbidden @show_path
      end

      test 'should return the directory' do
        api_get @show_path

        assert_api_conform status: 200
        assert_equal({ 'id' => @directory.id, 'type' => 'directory' }, json['data'].slice('id', 'type'))
        assert_equal @directory.id, json.dig('data', 'attributes', 'id')
        assert_not_includes json.dig('data', 'attributes'), 'comments'
        assert_includes json['links'], 'self'
      end

      test 'should return the coins, contacts and delivery zones of the directory' do
        FactoryBot.create(:coin_wallet, :bitcoin, walletable: @directory)
        FactoryBot.create(:contact_way, :email, value: 'foo@example.com', contactable: @directory)
        FactoryBot.create(:delivery_zone, :country_japan, deliverable: @directory)

        api_get @show_path

        assert_equal %w[bitcoin], json.dig('data', 'attributes', 'coins').pluck('name')
        assert_equal %w[email], json.dig('data', 'attributes', 'contacts').pluck('name')
        assert_equal %w[country], json.dig('data', 'attributes', 'delivery_zones').pluck('name')
      end

      test 'should include the comments of the directory when with_comments is true' do
        FactoryBot.create(:comment, commentable: @directory)

        api_get @show_path, with_comments: true

        assert_api_conform status: 200
        assert_equal 1, json.dig('data', 'attributes', 'comments').size
      end

      test 'should not return a disabled directory' do
        @directory.update!(enabled: false)

        api_get @show_path

        assert_api_conform status: 404
      end

      test 'should return an error when the directory does not exist' do
        api_get "#{INDEX_PATH}/unknown"

        assert_api_conform status: 404
        assert_api_error status: 404, title: 'Not Found',
                         detail: I18n.t('exceptions.directory.not_found', locale: :en)
      end
    end
  end
end
