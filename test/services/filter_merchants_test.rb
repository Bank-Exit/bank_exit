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
    [[], false, %i[onchain lightning companion contactless june]],
    [['bitcoin'], true, %i[onchain]],
    [['bitcoin'], false, %i[onchain lightning companion contactless]],
    [['lightning'], false, %i[onchain lightning companion contactless]],
    [['lightning'], true, %i[onchain]]
  ].each do |coins, onchain_only, kinds|
    test "should list the #{kinds.to_sentence} merchants for #{coins} with onchain only at #{onchain_only}" do
      merchants = {
        onchain: FactoryBot.create(:merchant, :bitcoin, :lightning, :monero),
        lightning: FactoryBot.create(:merchant, :lightning),
        companion: FactoryBot.create(:merchant, :lightning_companion_app),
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

  test 'should list the merchants open at their local time' do
    # Wednesday, 9:30 in Paris.
    travel_to Time.find_zone!('UTC').parse('2026-12-16 08:30')

    open_in_france = FactoryBot.create(:merchant, country: 'FR', opening_hours: 'Mo-Fr 09:00-18:00')
    FactoryBot.create(:merchant, country: 'GB', opening_hours: 'Mo-Fr 09:00-18:00')
    FactoryBot.create(:merchant, country: 'FR', opening_hours: 'We off')
    FactoryBot.create(:merchant, country: 'FR', opening_hours: nil)

    assert_contains_exactly [open_in_france], FilterMerchants.call(open_now: true)
  end

  test 'should list the merchants added recently' do
    recent = FactoryBot.create(:merchant, created_at: 1.day.ago)
    FactoryBot.create(:merchant, created_at: 2.months.ago)

    assert_equal [recent], FilterMerchants.call(recently_added: true).to_a
  end

  test 'should keep the order and the other filters of the merchants open now' do
    old = FactoryBot.create(:merchant, :monero, country: 'FR', opening_hours: '24/7', created_at: 2.days.ago)
    recent = FactoryBot.create(:merchant, :monero, country: 'FR', opening_hours: '24/7')
    FactoryBot.create(:merchant, :bitcoin, country: 'FR', opening_hours: '24/7')

    assert_equal [recent, old], FilterMerchants.call(open_now: true, coins: ['monero']).to_a
  end

  %w[EU SA].each do |continent|
    test "should list the merchants of the continent #{continent}" do
      merchants = %w[EU SA].index_with { FactoryBot.create(:merchant, continent_code: it) }

      assert_contains_exactly [merchants[continent]], FilterMerchants.call(continent: continent)
    end
  end
end
