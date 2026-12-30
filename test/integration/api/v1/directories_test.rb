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
        assert_not_includes json.dig('data', 0, 'attributes'), 'comments'
      end

      test 'should link the other pages of the directories' do
        @directory.update!(position: 1)
        second = FactoryBot.create(:directory, position: 2)
        FactoryBot.create(:directory, position: 3)

        api_get INDEX_PATH, page: 2, per: 1

        assert_api_conform status: 200
        assert_equal %w[first last next previous], json['links'].keys.sort
        assert_equal [second.id], json['data'].pluck('id')
        assert_equal(
          { 'current_page' => 2, 'total_pages' => 3, 'per_page' => 1, 'items_count' => 3 },
          json['meta']
        )
      end

      test 'should filter the directories by query, category and coins' do
        matching = FactoryBot.create(:directory, name: 'Media', category: :media)
        FactoryBot.create(:coin_wallet, :bitcoin, walletable: matching)

        {
          { query: 'Media' } => [matching.id],
          { category: 'media' } => [matching.id],
          { coins: %w[bitcoin] } => [matching.id]
        }.each do |filter, expected_ids|
          api_get INDEX_PATH, **filter

          assert_api_conform status: 200
          assert_equal expected_ids, json['data'].pluck('id'), filter.inspect
        end
      end

      test 'should filter the directories by each delivery zone' do
        directories = {
          world: { mode: :world, value: '' },
          continent_asia: { mode: :continent, value: 'AS' },
          country_france: { mode: :country, value: 'FR' },
          country_japan: { mode: :country, value: 'JP' },
          region_ile_de_france: { mode: :region, value: 'FR-IDF' },
          department_paris: { mode: :department, value: 'FR-75' },
          city_paris: { mode: :city, value: 'Paris' }
        }.transform_values { FactoryBot.create(:delivery_zone, **it).deliverable }

        {
          { world: true } => %i[world],
          { continent: 'AS' } => %i[world continent_asia],
          { country: 'FR' } => %i[world country_france],
          { country: 'JP' } => %i[world continent_asia country_japan],
          { region: 'FR-IDF' } => %i[world country_france region_ile_de_france],
          { department: 'FR-75' } => %i[
            world country_france region_ile_de_france department_paris
          ],
          { city: 'Paris' } => %i[
            world country_france region_ile_de_france department_paris city_paris
          ]
        }.each do |filter, zones|
          api_get INDEX_PATH, **filter

          expected_ids = directories.values_at(*zones).map(&:id).sort

          assert_api_conform status: 200
          assert_equal expected_ids, json['data'].pluck('id').sort, filter.inspect
        end
      end

      test 'should include the comments in the index when requested' do
        FactoryBot.create(:comment, commentable: @directory)

        api_get INDEX_PATH, with_comments: true

        assert_api_conform status: 200
        assert_equal ['Foobar comment'],
                     json.dig('data', 0, 'attributes', 'comments').pluck('content')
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
