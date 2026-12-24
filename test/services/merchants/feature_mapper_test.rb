require 'test_helper'

module Merchants
  class FeatureMapperTest < ActiveSupport::TestCase
    PROPERTIES = {
      'currency:XBT' => 'yes',
      'name' => 'Foobar',
      'payment:lightning' => 'yes',
      'payment:lightning_contactless' => 'yes',
      'payment:onchain' => 'yes',
      'phone' => '+331234567890',
      'shop' => 'jewelry',
      'source' => 'foobar',
      'survey:date' => '2024-07-23',
      'website' => 'https://foobar.com/',
      'contact:facebook' => 'https://facebook.com/profile.php?id=foobar'
    }.freeze

    test 'should map the social contacts' do
      attributes = map_feature(PROPERTIES)

      assert_equal 'https://facebook.com/profile.php?id=foobar', attributes[:contact_facebook]
      assert_equal({ contact_instagram: nil, contact_tiktok: nil, contact_session: nil },
                   attributes.slice(:contact_instagram, :contact_tiktok, :contact_session))
    end

    # Changes of the properties => expected attributes
    {
      'the name' => [{ 'name' => 'John Doe' }, { name: 'John Doe' }],
      'the English name without name' => [{ 'name' => nil, 'name:en' => 'Name English' }, { name: 'Name English' }],
      'the brand without name' => [{ 'name' => nil, 'brand' => 'MYBRAND' }, { name: 'MYBRAND' }],
      'the identifier without name nor brand' => [{ 'name' => nil }, { name: 'node/123456789' }],
      'the street' => [{ 'addr:street' => 'Liberty Street' }, { street: 'Liberty Street' }],
      'the contact street' => [{ 'contact:street' => 'Liberty Street' }, { street: 'Liberty Street' }],
      'the place as street' => [{ 'addr:place' => 'Liberty Street' }, { street: 'Liberty Street' }],
      'no street' => [{}, { street: nil }],
      'the website' => [{ 'website' => 'https://mywebsite.com' }, { website: 'https://mywebsite.com' }],
      'the website without its parameters' => [{ 'website' => 'https://mywebsite.com/foobar?foo=bar' },
                                               { website: 'https://mywebsite.com/foobar' }],
      'no website' => [{ 'website' => nil }, { website: nil }],
      'the contact website' => [{ 'website' => nil, 'contact:website' => 'https://mywebsite.com' },
                                { website: 'https://mywebsite.com' }],
      'the contact website without its parameters' => [
        { 'website' => nil, 'contact:website' => 'https://mywebsite.com/foobar?foo=bar' },
        { website: 'https://mywebsite.com/foobar' }
      ],
      'no phone' => [{ 'phone' => nil }, { phone: nil }],
      'the phone' => [{ 'phone' => '+1234567890' }, { phone: '+1234567890' }],
      'the first phone of a list' => [{ 'phone' => '+1234567890;+0987654321' }, { phone: '+1234567890' }],
      'the phone rather than the mobile' => [{ 'phone' => '+1234567890', 'mobile' => '+0987654321' },
                                             { phone: '+1234567890' }],
      'no survey date' => [{ 'survey:date' => nil }, { last_survey_on: nil }],
      'the latest survey date' => [
        { 'survey:date' => '2020-01-01', 'survey:date:currency:XMR' => '2015-11-18',
          'check_date:currency:XBT' => '2025-07-20' },
        { last_survey_on: '2025-07-20' }
      ],
      'no survey date in the future' => [{ 'survey:date' => '2099-01-01' }, { last_survey_on: nil }],
      'the valid survey date' => [{ 'check_date' => 'fake', 'survey:date' => '2024-07-23' },
                                  { last_survey_on: '2024-07-23' }],
      'no survey date when it is too long' => [{ 'survey:date' => '1' * 200 }, { last_survey_on: nil }],
      'a KYC' => [{ 'payment:kyc' => 'yes' }, { ask_kyc: true }],
      'no KYC' => [{ 'payment:kyc' => 'no' }, { ask_kyc: false }],
      'an unknown KYC' => [{}, { ask_kyc: nil }]
    }.each do |description, (changes, expected)|
      test "should map #{description}" do
        attributes = map_feature(PROPERTIES.merge(changes).compact)

        assert_equal expected, attributes.slice(*expected.keys)
      end
    end

    %w[addr:country contact:country].each do |key|
      test "should not map the country from #{key}" do
        assert_not_includes map_feature(PROPERTIES.merge(key => 'France')).keys, :country
      end
    end

    test 'should not map the country without country' do
      assert_not_includes map_feature(PROPERTIES).keys, :country
    end

    # Bitcoin currency, payment properties => expected attributes
    [
      ['yes', {}, { coins: %w[bitcoin] }],
      ['yes', { 'payment:onchain' => 'yes' }, { coins: %w[bitcoin], bitcoin: true }],
      ['yes', { 'payment:onchain' => 'no' }, { coins: [], bitcoin: false }],
      ['yes', { 'payment:lightning' => 'yes' }, { coins: %w[bitcoin lightning], bitcoin: true, lightning: true }],
      ['yes', { 'payment:lightning_contactless' => 'yes' },
       { coins: %w[bitcoin lightning_contactless], bitcoin: true, contact_less: true }],
      ['no', { 'payment:onchain' => 'yes' }, { coins: %w[bitcoin], bitcoin: true }],
      ['no', { 'payment:lightning' => 'yes' }, { coins: %w[lightning], lightning: true }],
      ['no', { 'payment:lightning_contactless' => 'yes' }, { coins: %w[lightning_contactless], contact_less: true }]
    ].each do |currency, payments, expected|
      test "should map the coins of currency:XBT=#{currency} with #{payments}" do
        attributes = map_feature({ 'name' => 'Foobar', 'currency:XBT' => currency, **payments })

        assert_equal expected, attributes.slice(*expected.keys)
      end
    end

    test 'delivery zone should be read from delivery:zone' do
      assert_equal 'Paris', delivery_zone('delivery:zone' => 'Paris')
    end

    test 'delivery zone should be read from delivery:area' do
      assert_equal 'Paris', delivery_zone('delivery:area' => 'Paris')
    end

    test 'delivery zone should prefer delivery:zone to delivery:area' do
      assert_equal 'Paris', delivery_zone('delivery:zone' => 'Paris', 'delivery:area' => 'France')
    end

    test 'delivery zone should skip a blank delivery:zone' do
      assert_equal 'France', delivery_zone('delivery:zone' => '', 'delivery:area' => 'France')
    end

    test 'delivery zone should be nil without any key' do
      assert_nil delivery_zone({})
    end

    private

    def map_feature(properties)
      feature = {
        'type' => 'Feature',
        'id' => 'node/123456789',
        'properties' => properties,
        'geometry' => { 'type' => 'Point', 'coordinates' => [1.1111111, 48.48484848] }
      }

      FeatureMapper.new(feature).to_h
    end

    def delivery_zone(properties)
      map_feature({ 'name' => 'Foobar', 'delivery' => 'yes', **properties })[:delivery_zone]
    end
  end
end
