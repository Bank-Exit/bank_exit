require 'test_helper'

module Directories
  class FilterTest < ActiveSupport::TestCase
    # Geocoded IP addresses (see `test/fixtures/files/geocoder_stubs.yaml`)
    PARIS_IP = '127.0.0.1'.freeze
    JAPAN_IP = '127.0.0.2'.freeze
    UNKNOWN_IP = '127.0.0.3'.freeze
    MADRID_IP = '127.0.0.4'.freeze

    setup do
      @food = FactoryBot.create(:directory, name: 'Food', category: :food, position: 2)
      @media = FactoryBot.create(:directory, name: 'H16', category: :media, position: 1)
      @without_delivery_zone = FactoryBot.create(:directory, category: :association, name: 'John Doe')
      @japan = FactoryBot.create(:directory, category: :association, name: 'Japan Here')

      FactoryBot.create(:delivery_zone, :department_75, deliverable: @food)
      FactoryBot.create(:delivery_zone, :department_77, deliverable: @media)
      FactoryBot.create(:delivery_zone, :country_japan, deliverable: @japan)
    end

    test 'should list the directories by position without filters' do
      assert_equal [@media, @food, @without_delivery_zone, @japan], filter
    end

    test 'should filter the directories by query' do
      assert_equal [@media], filter(query: 'H16')
    end

    test 'should filter the directories by category' do
      assert_equal [@food], filter(category: 'food')
    end

    test 'should filter the directories by coin' do
      FactoryBot.create(:coin_wallet, walletable: @without_delivery_zone, coin: 'bitcoin')

      assert_equal [@without_delivery_zone], filter(coins: ['bitcoin'])
    end

    test 'should list the directories delivering around a French IP address' do
      ile_de_france, = create_regional_directories

      assert_contains_exactly [@food, ile_de_france], filter(around_me: '1', ip: PARIS_IP)
    end

    test 'should list the directories delivering around a Spanish IP address' do
      _, madrid = create_regional_directories

      assert_contains_exactly [madrid], filter(around_me: '1', ip: MADRID_IP)
    end

    test 'should list the directories delivering around a Japanese IP address' do
      create_regional_directories

      assert_contains_exactly [@japan], filter(around_me: '1', ip: JAPAN_IP)
    end

    test 'should list all the directories around an IP address which cannot be located' do
      regional_directories = create_regional_directories

      assert_contains_exactly [@media, @food, @without_delivery_zone, @japan, *regional_directories],
                              filter(around_me: '1', ip: UNKNOWN_IP)
    end

    private

    def filter(ip: PARIS_IP, **)
      Filter.call(**, ip: ip)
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
