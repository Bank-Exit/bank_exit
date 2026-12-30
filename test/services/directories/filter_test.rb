require 'test_helper'

module Directories
  class FilterTest < ActiveSupport::TestCase
    # Geocoded positions (see `test/fixtures/files/geocoder_stubs.yaml`)
    PARIS = { latitude: '48.857', longitude: '2.352' }.freeze
    TOKYO = { latitude: '35.69', longitude: '139.692' }.freeze
    OCEAN = { latitude: '0.0', longitude: '-30.0' }.freeze
    MADRID = { latitude: '40.417', longitude: '-3.704' }.freeze

    setup do
      @food = FactoryBot.create(:directory, name: 'Food', category: :food, position: 2)
      @media = FactoryBot.create(:directory, name: 'Media', category: :media, position: 1)
      @without_delivery_zone = FactoryBot.create(:directory, category: :association, name: 'John Doe')
      @japan = FactoryBot.create(:directory, category: :association, name: 'Japan')

      FactoryBot.create(:delivery_zone, :department_75, deliverable: @food)
      FactoryBot.create(:delivery_zone, :department_77, deliverable: @media)
      FactoryBot.create(:delivery_zone, :country_japan, deliverable: @japan)
    end

    test 'should list the directories by position without filters' do
      assert_equal [@media, @food, @without_delivery_zone, @japan], filter
    end

    test 'should filter the directories by query' do
      assert_equal [@media], filter(query: 'Media')
    end

    test 'should filter the directories by category' do
      assert_equal [@food], filter(category: 'food')
    end

    test 'should filter the directories by string keys' do
      assert_equal [@japan], filter(**{ 'country' => 'JP' })
    end

    test 'should filter the directories by coin' do
      FactoryBot.create(:coin_wallet, walletable: @without_delivery_zone, coin: 'bitcoin')

      assert_equal [@without_delivery_zone], filter(coins: ['bitcoin'])
    end

    test 'should list the directories delivering around a French position' do
      ile_de_france, = create_regional_directories

      assert_contains_exactly [@food, ile_de_france], filter(around_me: '1', **PARIS)
    end

    test 'should list the directories delivering around a Spanish position' do
      _, madrid = create_regional_directories

      assert_contains_exactly [madrid], filter(around_me: '1', **MADRID)
    end

    test 'should list the directories delivering around a Japanese position' do
      create_regional_directories

      assert_contains_exactly [@japan], filter(around_me: '1', **TOKYO)
    end

    test 'should list all the directories around a position which cannot be located' do
      regional_directories = create_regional_directories

      assert_contains_exactly [@media, @food, @without_delivery_zone, @japan, *regional_directories],
                              filter(around_me: '1', **OCEAN)
    end

    test 'should round an exact position before locating it' do
      ile_de_france, = create_regional_directories

      assert_contains_exactly [@food, ile_de_france],
                              filter(around_me: '1', latitude: '48.85661', longitude: '2.35222')
    end

    {
      'a latitude beyond the poles' => { latitude: '90.1', longitude: '2.352' },
      'a longitude beyond the antimeridian' => { latitude: '48.857', longitude: '-180.1' },
      'an infinite coordinate' => { latitude: 'Infinity', longitude: '2.352' },
      'a coordinate which is not a number' => { latitude: 'NaN', longitude: '2.352' }
    }.each do |data, position|
      test "should not locate #{data}" do
        filter = Filter.new(around_me: '1', **position)

        assert_not filter.around_me?
      end
    end

    test 'should list all the directories around me without position' do
      regional_directories = create_regional_directories

      assert_contains_exactly [@media, @food, @without_delivery_zone, @japan, *regional_directories],
                              filter(around_me: '1')
    end

    private

    def filter(**)
      Filter.call(**)
    end

    # @return [Array(Directory, Directory)] the directories of Île-de-France and of Madrid
    def create_regional_directories
      { 'Île-de-France' => 'FR-IDF', 'Madrid' => 'ES-MD' }.map do |name, region|
        FactoryBot.create(:directory, name: name).tap do |directory|
          FactoryBot.create(:delivery_zone, mode: :region, value: region, deliverable: directory)
        end
      end
    end
  end
end
