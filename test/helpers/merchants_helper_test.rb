require 'test_helper'

class MerchantsHelperTest < ActionView::TestCase
  test 'should show the category of a merchant with its icon' do
    badge = category_badge({ category: 'bakery', icon: 'bakery' }).at_css('span.badge')

    assert_equal %w[badge badge-warning], badge.classes.grep(/\Abadge/)
    assert_equal I18n.t('categories.bakery'), badge.text.squish
    assert_equal '/map/spritesheet.svg#bakery', badge.at_css('svg.size-5 use')['href']
  end

  test 'should show a small category badge with a small icon' do
    badge = category_badge({ category: 'bakery' }, size: :sm, color: 'badge-secondary').at_css('span.badge')

    assert_equal %w[badge badge-sm badge-secondary], badge.classes.grep(/\Abadge/)
    assert badge.at_css('svg.size-4')
  end

  test 'should show nothing without category' do
    assert_empty category_badge({ category: nil }).children
  end

  private

  def category_badge(attributes, **)
    merchant = MerchantDecorator.new(FactoryBot.build(:merchant, **attributes))

    Nokogiri::HTML.fragment(merchant_category_badge(merchant, **).to_s)
  end
end
