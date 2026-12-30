require 'test_helper'

class MerchantBlueprintTest < ActiveSupport::TestCase
  test 'should render the attributes of a merchant' do
    merchant = FactoryBot.create(
      :merchant,
      identifier: '123456', name: 'FooBar', description: 'Lorem ipsum !', category: 'toys',
      house_number: '1', street: 'Foobar street', postcode: '1234', city: 'Baz', country: 'FR',
      coins: %w[bitcoin monero], last_survey_on: '2025-09-25', opening_hours: '*',
      website: 'https://example.com', email: 'foo@example.com', phone: '111222333',
      contact_odysee: 'https://www.odysee.com/FooBar', contact_nostr: 'https://njump.to/npub1foobar'
    )

    expected = {
      id: '123456',
      name: 'FooBar',
      description: 'Lorem ipsum !',
      category: 'toys',
      coins: %w[bitcoin monero],
      ask_kyc: nil,
      last_survey_on: '2025-09-25',
      opening_hours: '*',
      website: 'https://example.com',
      email: 'foo@example.com',
      phone: '111222333',
      merchant_url: Rails.application.routes.url_helpers.merchant_url(merchant),
      address: { house_number: '1', street: 'Foobar street', postcode: '1234', city: 'Baz', country: 'FR' },
      social_contacts: { odysee: 'https://www.odysee.com/FooBar', nostr: 'https://njump.to/npub1foobar' }
    }

    assert_equal expected, MerchantBlueprint.render_as_hash(merchant)
  end

  test 'should expose the public identifier of a non-node merchant' do
    merchant = FactoryBot.create(:merchant, identifier: '123', original_identifier: 'way/123')

    json = MerchantBlueprint.render_as_hash(merchant)

    assert_equal '123~', json[:id]
    assert_includes json[:merchant_url], '/123~-'
  end

  test 'should render the URL of the logo and of the banner' do
    merchant = FactoryBot.create(:merchant, :with_logo, :with_banner)
    json = MerchantBlueprint.render_as_hash(merchant)
    url_helpers = Rails.application.routes.url_helpers

    assert_equal url_helpers.rails_blob_url(merchant.logo), json[:logo_url]
    assert_equal url_helpers.rails_blob_url(merchant.banner), json[:banner_url]
  end
end
