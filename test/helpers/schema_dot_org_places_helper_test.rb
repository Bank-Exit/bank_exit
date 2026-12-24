require 'test_helper'

class SchemaDotOrgPlacesHelperTest < ActionView::TestCase
  test 'should describe the payment of a directory as the one of a merchant' do
    directory = FactoryBot.create(:directory)
    FactoryBot.create(:coin_wallet, :bitcoin, walletable: directory)
    FactoryBot.create(:coin_wallet, :monero, walletable: directory)
    FactoryBot.create(:coin_wallet, :june, walletable: directory, enabled: false)

    json = schema_dot_org_directory(directory)

    assert_equal 'Cryptocurrency', json[:paymentAccepted]
    assert_equal 'BTC, XMR', json[:currenciesAccepted]
    assert_not json.key?(:acceptedPaymentMethod)
  end

  test 'should give the contacts of a directory their own properties' do
    directory = FactoryBot.create(:directory)
    FactoryBot.create(:contact_way, :email, value: 'foo@example.test', contactable: directory)
    FactoryBot.create(:contact_way, :phone, value: '+33123456789', contactable: directory)
    FactoryBot.create(:contact_way, :website, value: 'https://foo.example.test', contactable: directory)
    twitter = FactoryBot.create(:contact_way, :twitter, value: 'foo', contactable: directory)

    json = schema_dot_org_directory(directory)

    assert_equal(
      { email: 'foo@example.test', telephone: '+33123456789', url: 'https://foo.example.test',
        sameAs: [twitter.value] },
      json.slice(:email, :telephone, :url, :sameAs)
    )
  end

  test 'should describe a directory with its description, address and logo' do
    directory = FactoryBot.create(:directory, :with_logo)
    # Not saved: the geocoding would replace the address.
    directory.build_address(house_number: '12', street: 'Rue Exemple', postcode: '75000', city: 'Paris',
                            country_code: 'fr')

    json = schema_dot_org_directory(directory)

    assert_equal directory.description, json[:description]
    assert_equal({ '@type': 'PostalAddress', streetAddress: '12 Rue Exemple', postalCode: '75000',
                   addressLocality: 'Paris', addressCountry: 'fr' }, json[:address])
    assert_predicate json[:logo], :present?
  end

  test 'should give the street of a merchant without house number' do
    merchant = FactoryBot.build(:merchant, house_number: nil, street: 'Rue Exemple')

    assert_equal 'Rue Exemple', schema_dot_org_merchant_address(merchant)[:streetAddress]
  end

  test 'should rate a merchant from its comments which are not flagged, on the form scale' do
    merchant = merchant_with_comments(ratings: [4, 2], flagged_rating: 1)

    assert_equal({ '@type': 'AggregateRating', ratingValue: 3.0, bestRating: 5, worstRating: 1, reviewCount: 2 },
                 schema_dot_org_merchant(merchant)[:aggregateRating])
  end

  test 'should list the reviews of a merchant without its flagged comments' do
    merchant = merchant_with_comments(ratings: [4], flagged_rating: 1)

    reviews = schema_dot_org_merchant(merchant)[:review]

    assert_equal [{ '@type': 'Rating', ratingValue: 4, bestRating: 5, worstRating: 1 }], reviews.pluck(:reviewRating)
  end

  test 'should name the anonymous author of a review as unknown' do
    merchant = merchant_with_comments(ratings: [4])

    review = schema_dot_org_merchant(merchant)[:review].sole

    assert_equal I18n.t('unknown'), review.dig(:author, :name)
  end

  test 'should not rate a merchant with flagged comments only' do
    merchant = merchant_with_comments(ratings: [], flagged_rating: 1)

    json = schema_dot_org_merchant(merchant)

    assert_nil json[:aggregateRating]
    assert_nil json[:review]
  end

  private

  # Set by `ApplicationController` in the views. Forced to true for
  # the test.
  def comments_enabled?
    true
  end

  # @param ratings [Array<Integer>] ratings of the available comments
  # @param flagged_rating [Integer, nil] rating of a flagged comment
  # @return [MerchantDecorator]
  def merchant_with_comments(ratings:, flagged_rating: nil)
    merchant = FactoryBot.create(:merchant)
    ratings.each { FactoryBot.create(:comment, commentable: merchant, rating: it) }
    FactoryBot.create(:comment, :flagged, commentable: merchant, rating: flagged_rating) if flagged_rating

    merchant.decorate
  end
end
