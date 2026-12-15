require 'test_helper'

class FilterMerchantsTest < ActiveSupport::TestCase
  test 'should list the merchants matching the query, the category and the coins' do
    matching = FactoryBot.create(:merchant, name: 'foobar', category: 'restaurant', coins: %w[bitcoin monero],
                                            bitcoin: true, lightning: true, monero: true)
    FactoryBot.create(:merchant, name: 'foobar')
    FactoryBot.create(:merchant, category: 'restaurant')
    FactoryBot.create(:merchant, coins: ['bitcoin'])
    FactoryBot.create(:merchant, full_address: '1 street foobar, CITY')
    FactoryBot.create(:merchant, name: 'Do not match')
    FactoryBot.create(:merchant, category: 'shopping')
    FactoryBot.create(:merchant, coins: ['june'])

    assert_contains_exactly [matching],
                            FilterMerchants.call(query: 'foobar', category: 'restaurant', coins: ['bitcoin'])
  end

  # Coins, onchain only => kinds of the listed merchants
  [
    [[], true, %i[onchain june]],
    [[], false, %i[onchain lightning contactless june]],
    [['bitcoin'], true, %i[onchain]],
    [['bitcoin'], false, %i[onchain lightning contactless]]
  ].each do |coins, onchain_only, kinds|
    test "should list the #{kinds.to_sentence} merchants for #{coins} with onchain only at #{onchain_only}" do
      merchants = {
        onchain: FactoryBot.create(:merchant, :bitcoin, :lightning, :monero),
        lightning: FactoryBot.create(:merchant, :lightning),
        contactless: FactoryBot.create(:merchant, :lightning_contactless),
        june: FactoryBot.create(:merchant, :june)
      }

      assert_contains_exactly merchants.values_at(*kinds),
                              FilterMerchants.call(onchain_only: onchain_only, coins: coins)
    end
  end

  test 'should list the merchants by survey date, the ones without survey last' do
    never_surveyed = FactoryBot.create(:merchant, last_survey_on: nil)
    surveyed_long_ago = FactoryBot.create(:merchant, last_survey_on: 2.years.ago)
    surveyed_recently = FactoryBot.create(:merchant, last_survey_on: 1.day.ago)

    assert_equal [surveyed_recently, surveyed_long_ago, never_surveyed], FilterMerchants.call(order_by_survey: true)
  end

  %w[EU SA].each do |continent|
    test "should list the merchants of the continent #{continent}" do
      merchants = %w[EU SA].index_with { FactoryBot.create(:merchant, continent_code: it) }

      assert_contains_exactly [merchants[continent]], FilterMerchants.call(continent: continent)
    end
  end
end
