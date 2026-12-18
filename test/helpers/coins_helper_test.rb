require 'test_helper'

class CoinsHelperTest < ActionView::TestCase
  test 'should give the logo of each coin of the search filters' do
    logos = search_filter_coin_logos

    assert_equal MerchantSearchQuery::COIN_ALIASES.keys, logos.keys
    assert_match %r{/coins/logo-lightning(-\w+)?\.svg\z}, logos['lightning']
  end
end
