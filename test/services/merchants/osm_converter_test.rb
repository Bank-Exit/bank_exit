require 'test_helper'

module Merchants
  class OSMConverterTest < ActiveSupport::TestCase
    test 'should convert a merchant proposal to OSM tags' do
      merchant_proposal = FactoryBot.build_stubbed(
        :merchant_proposal,
        name: 'John Doe', email: 'foobar@example.com', phone: '+1234567890', website: 'https://example.com',
        category: :bakery, street: '1 Foobar Street', postcode: '1234ABC', city: 'Barbaz', country: 'CH',
        coins: %w[bitcoin monero gold], ask_kyc: false, description: 'Lorem ipsum dolor sit amet',
        contact_twitter: 'foobarbaz', contact_facebook: 'https://facebook.com/Foobar', last_survey_on: '2025-11-11',
        delivery: true, latitude: 123.456, longitude: 456.123, opening_hours: 'Mo-Su 09:00-18:00'
      )

      expected = <<~TEXT.chomp
        name=John Doe
        category=Bakery
        description=Lorem ipsum dolor sit amet
        email=foobar@example.com
        phone=+1234567890
        website=https://example.com
        addr:street=1 Foobar Street
        addr:postcode=1234ABC
        addr:city=Barbaz
        addr:country=CH
        payment:onchain=yes
        currency:XBT=yes
        currency:XMR=yes
        payment:gold=yes
        payment:kyc=no
        contact:facebook=https://facebook.com/Foobar
        contact:twitter=https://x.com/foobarbaz
        delivery=yes
        opening_hours=Mo-Su 09:00-18:00
        survey:date=2025-11-11
        source=<insert Github issue URL here>
      TEXT

      assert_equal expected, OSMConverter.call(merchant_proposal)
    end

    Merchant::SOCIAL_NETWORKS.each do |network|
      test "should convert the #{network} contact of a proposal" do
        merchant_proposal = FactoryBot.build_stubbed(:merchant_proposal, "contact_#{network}": 'foobar')

        assert_match(/^contact:#{network}=.*foobar$/, OSMConverter.call(merchant_proposal))
      end
    end

    # Attributes of the proposal => [present tags, absent tags]
    {
      { contact_nostr: nil } => [[], ['contact:nostr']],
      { contact_nostr: 'npub1foobar' } => [['contact:nostr=https://njump.to/npub1foobar'], []],
      { ask_kyc: nil } => [[], ['payment:kyc']],
      { ask_kyc: true } => [['payment:kyc=yes'], []],
      { ask_kyc: false } => [['payment:kyc=no'], []],
      { delivery: false, delivery_zone: nil } => [[], ['delivery=yes', 'delivery:zone=']],
      { delivery: true, delivery_zone: 'World' } => [['delivery=yes', 'delivery:zone=World'], []],
      { delivery: true, delivery_zone: nil } => [['delivery=yes'], ['delivery:zone=']],
      { coins: [] } => [[], %w[payment:onchain currency:XBT currency:XMR currency:XG1]],
      { coins: ['bitcoin'] } => [%w[payment:onchain=yes currency:XBT=yes], %w[currency:XMR currency:XG1]],
      { coins: ['monero'] } => [%w[payment:onchain=yes currency:XMR=yes], %w[currency:XBT currency:XG1]],
      { coins: ['june'] } => [%w[payment:onchain=yes currency:XG1=yes], %w[currency:XBT currency:XMR]],
      { coins: ['silver'] } => [%w[silver=yes], %w[payment:onchain currency:XBT currency:XMR currency:XG1 gold]],
      { coins: ['gold'] } => [%w[gold=yes], %w[payment:onchain currency:XBT currency:XMR currency:XG1 silver]]
    }.each do |attributes, (present_tags, absent_tags)|
      test "should convert the tags of a proposal with #{attributes}" do
        tags = OSMConverter.call(FactoryBot.build_stubbed(:merchant_proposal, **attributes))

        present_tags.each { assert_includes tags, it }
        absent_tags.each { assert_not_includes tags, it }
      end
    end
  end
end
