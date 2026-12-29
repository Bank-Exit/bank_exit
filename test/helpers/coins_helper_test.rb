require 'test_helper'

class CoinsHelperTest < ActionView::TestCase
  test 'should give the logo of each coin of the search filters' do
    logos = search_filter_coin_logos

    assert_equal MerchantSearchQuery::COIN_ALIASES.keys, logos.keys
    assert_match %r{/coins/logo-lightning(-\w+)?\.svg\z}, logos['lightning']
  end

  test 'should render every given coin without filtering' do
    logos = group_coins_list(%w[lightning lightning_companion_app]).scan(/logo-lightning[^"]*/)

    assert_equal 2, logos.size
  end
end
