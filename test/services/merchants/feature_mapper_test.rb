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
      'website' => 'https://example.com/',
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
      'the name' => [{ 'name' => 'John Doe' }, { name_en: 'John Doe' }],
      'the English name without name' => [{ 'name' => nil, 'name:en' => 'Name English' }, { name_en: 'Name English' }],
      'the brand without name' => [{ 'name' => nil, 'brand' => 'MYBRAND' }, { name_en: 'MYBRAND' }],
      'the identifier without name nor brand' => [{ 'name' => nil }, { name_en: 'node/123456789' }],
      'the street' => [{ 'addr:street' => 'Liberty Street' }, { street: 'Liberty Street' }],
      'the contact street' => [{ 'contact:street' => 'Liberty Street' }, { street: 'Liberty Street' }],
      'the place as street' => [{ 'addr:place' => 'Liberty Street' }, { street: 'Liberty Street' }],
      'no street' => [{}, { street: nil }],
      'the website' => [{ 'website' => 'https://example.com' }, { website: 'https://example.com' }],
      'the website without its parameters' => [{ 'website' => 'https://example.com/foobar?foo=bar' },
                                               { website: 'https://example.com/foobar' }],
      'no website' => [{ 'website' => nil }, { website: nil }],
      'the contact website' => [{ 'website' => nil, 'contact:website' => 'https://example.com' },
                                { website: 'https://example.com' }],
      'the contact website without its parameters' => [
        { 'website' => nil, 'contact:website' => 'https://example.com/foobar?foo=bar' },
        { website: 'https://example.com/foobar' }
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

    test 'should map the plain description to the English column only' do
      attributes = map_feature({ 'description' => 'Fresh bread' })

      assert_equal 'Fresh bread', attributes[:description_en]
      assert_nil attributes[:description_fr]
    end

    test 'should prefer the localized description keys' do
      properties = {
        'description' => 'Fresh bread',
        'description:en' => 'Fresh bread in English',
        'description:fr' => 'Pain frais'
      }
      attributes = map_feature(properties)

      assert_equal 'Fresh bread in English', attributes[:description_en]
      assert_equal 'Pain frais', attributes[:description_fr]
    end

    test 'should leave the columns without their own key nil' do
      properties = { 'description:en' => 'Fresh bread', 'description:fr' => 'Pain frais' }
      attributes = map_feature(properties)

      assert_nil attributes[:description_es]
      assert_nil attributes[:description_de]
      assert_nil attributes[:description_it]
    end

    test 'should promote a lone localized description to the English column' do
      attributes = map_feature({ 'description:fr' => 'Pain frais' })

      assert_equal 'Pain frais', attributes[:description_fr]
      assert_equal 'Pain frais', attributes[:description_en]
      assert_nil attributes[:description_es]
    end

    test 'should map the note to the English column only' do
      attributes = map_feature({ 'note' => 'Some note' })

      assert_equal 'Some note', attributes[:description_en]
      assert_nil attributes[:description_fr]
    end

    test 'should prefer the description to the note' do
      attributes = map_feature({ 'description' => 'Fresh bread', 'note' => 'Some note' })

      assert_equal 'Fresh bread', attributes[:description_en]
    end

    test 'should prefer a localized description to the note' do
      attributes = map_feature({ 'note' => 'Some note', 'description:fr' => 'Pain frais' })

      assert_equal 'Pain frais', attributes[:description_en]
    end

    test 'should prefer the plain description to another locale one' do
      attributes = map_feature({ 'description' => 'Fresh bread', 'description:fr' => 'Pain frais' })

      assert_equal 'Fresh bread', attributes[:description_en]
      assert_equal 'Pain frais', attributes[:description_fr]
    end

    test 'should keep a blank localized description nil' do
      attributes = map_feature({ 'description:en' => 'Fresh bread', 'description:fr' => '' })

      assert_equal 'Fresh bread', attributes[:description_en]
      assert_nil attributes[:description_fr]
    end

    test 'should map no description without any key' do
      attributes = map_feature({})

      assert_nil attributes[:description_en]
      assert_nil attributes[:description_fr]
    end

    test 'should map the plain name to the English column only' do
      attributes = map_feature({ 'name' => 'Foobar' })

      assert_equal 'Foobar', attributes[:name_en]
      assert_nil attributes[:name_fr]
    end

    test 'should prefer the localized name keys' do
      properties = {
        'name' => 'Foobar',
        'name:en' => 'Foobar in English',
        'name:fr' => 'Foobar en français'
      }
      attributes = map_feature(properties)

      assert_equal 'Foobar in English', attributes[:name_en]
      assert_equal 'Foobar en français', attributes[:name_fr]
    end

    test 'should leave the name columns without their own key nil' do
      properties = { 'name:en' => 'Foobar', 'name:fr' => 'Foobar FR' }
      attributes = map_feature(properties)

      assert_nil attributes[:name_es]
      assert_nil attributes[:name_de]
      assert_nil attributes[:name_it]
    end

    test 'should promote a lone localized name to the English column' do
      attributes = map_feature({ 'name:fr' => 'Foobar FR' })

      assert_equal 'Foobar FR', attributes[:name_fr]
      assert_equal 'Foobar FR', attributes[:name_en]
      assert_nil attributes[:name_es]
    end

    test 'should prefer the plain name to the brand for the English column' do
      attributes = map_feature({ 'name' => 'Foobar', 'brand' => 'MYBRAND' })

      assert_equal 'Foobar', attributes[:name_en]
    end

    test 'should prefer the brand to a localized name for the English column' do
      attributes = map_feature({ 'brand' => 'MYBRAND', 'name:fr' => 'Foobar FR' })

      assert_equal 'MYBRAND', attributes[:name_en]
      assert_equal 'Foobar FR', attributes[:name_fr]
    end

    test 'should keep a blank localized name nil' do
      attributes = map_feature({ 'name:en' => 'Foobar', 'name:fr' => '' })

      assert_equal 'Foobar', attributes[:name_en]
      assert_nil attributes[:name_fr]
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
      ['yes', { 'payment:lightning:requires_companion_app' => 'yes' },
       { coins: %w[bitcoin lightning lightning_companion_app], bitcoin: true, lightning: true }],
      ['yes', { 'payment:lightning_contactless' => 'yes' },
       { coins: %w[bitcoin lightning_contactless], bitcoin: true, contact_less: true }],
      ['no', { 'payment:onchain' => 'yes' }, { coins: %w[bitcoin], bitcoin: true }],
      ['no', { 'payment:lightning' => 'yes' }, { coins: %w[lightning], lightning: true }],
      ['no', { 'payment:lightning:requires_companion_app' => 'yes' },
       { coins: %w[lightning lightning_companion_app], lightning: true }],
      ['no', { 'payment:lightning_contactless' => 'yes' }, { coins: %w[lightning_contactless], contact_less: true }]
    ].each do |currency, payments, expected|
      test "should map the coins of currency:XBT=#{currency} with #{payments}" do
        attributes = map_feature({ 'name' => 'Foobar', 'currency:XBT' => currency, **payments })

        assert_equal expected, attributes.slice(*expected.keys)
      end
    end

    %w[silver gold].each do |coin|
      test "should map payment:#{coin} as a standalone coin" do
        attributes = map_feature({ 'name' => 'Foobar', "payment:#{coin}" => 'yes' })

        assert_equal [coin], attributes[:coins]
        assert attributes[coin.to_sym]
      end
    end

    test 'should read the delivery zone from delivery:zone' do
      assert_equal 'Paris', delivery_zone('delivery:zone' => 'Paris')
    end

    test 'should read the delivery zone from delivery:area' do
      assert_equal 'Paris', delivery_zone('delivery:area' => 'Paris')
    end

    test 'should prefer delivery:zone to delivery:area as delivery zone' do
      assert_equal 'Paris', delivery_zone('delivery:zone' => 'Paris', 'delivery:area' => 'France')
    end

    test 'should skip a blank delivery:zone' do
      assert_equal 'France', delivery_zone('delivery:zone' => '', 'delivery:area' => 'France')
    end

    test 'should not have a delivery zone without any key' do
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
