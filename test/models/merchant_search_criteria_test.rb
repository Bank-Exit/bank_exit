require 'test_helper'

class MerchantSearchCriteriaTest < ActiveSupport::TestCase
  test 'should have no criteria by default' do
    criteria = MerchantSearchCriteria.new

    assert_nil criteria.query
    assert_equal [], criteria.coins
    assert_not criteria.with_atms
  end

  test 'should ignore the blank values' do
    criteria = MerchantSearchCriteria.new(query: '', country: '', coins: [''])

    assert_nil criteria.query
    assert_nil criteria.country
    assert_equal [], criteria.coins
  end

  {
    true => true, 'true' => true, '1' => true,
    false => false, 'false' => false, '0' => false, nil => false
  }.each do |input, expected|
    test "should cast the #{input.inspect} flag to #{expected}" do
      assert_equal expected, MerchantSearchCriteria.new(with_atms: input).with_atms
    end
  end

  test 'should prefix its cache key with the merchants filter prefix' do
    assert_match(/\AMERCHANTS_FILTER:/, MerchantSearchCriteria.new.cache_key)
  end

  test 'should have the same cache key for equivalent criteria' do
    assert_equal MerchantSearchCriteria.new(with_atms: nil).cache_key,
                 MerchantSearchCriteria.new(with_atms: 'false').cache_key
  end

  test 'should change its cache key when the ATMs are included' do
    assert_not_equal MerchantSearchCriteria.new.cache_key, MerchantSearchCriteria.new(with_atms: true).cache_key
  end

  test 'should include the filled criteria in its cache key' do
    cache_key = MerchantSearchCriteria.new(query: 'bread', coins: %w[monero june]).cache_key

    assert_includes cache_key, 'query=bread'
    assert_includes cache_key, 'coins=monero-june'
  end

  test 'should give the keywords of FilterMerchants' do
    assert_nothing_raised { FilterMerchants.call(**MerchantSearchCriteria.new.to_h) }
  end
end
