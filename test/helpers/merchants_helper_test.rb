require 'test_helper'

class MerchantsHelperTest < ActionView::TestCase
  test 'should show the category of a merchant with its icon' do
    badge = render_badge({ category: 'bakery', icon: 'bakery' }).at_css('span.badge')

    assert_equal %w[badge badge-warning], badge.classes.grep(/\Abadge/)
    assert_equal I18n.t('categories.bakery'), badge.text.squish
    assert_equal '/map/spritesheet.svg#bakery', badge.at_css('svg.size-5 use')['href']
  end

  test 'should show a small category badge with a small icon' do
    badge = render_badge({ category: 'bakery' }, size: :sm, color: 'badge-secondary').at_css('span.badge')

    assert_equal %w[badge badge-sm badge-secondary], badge.classes.grep(/\Abadge/)
    assert badge.at_css('svg.size-4')
  end

  test 'should show an extra small category badge with an extra small icon' do
    badge = render_badge({ category: 'bakery' }, size: :xs).at_css('span.badge')

    assert_includes badge.classes, 'badge-xs'
    assert badge.at_css('svg.size-3')
  end

  test 'should show nothing without category' do
    assert_empty render_badge({ category: nil }).children
  end

  test 'should show the badge of a recently added merchant' do
    merchant = FactoryBot.build(:merchant, created_at: 1.day.ago)
    badge = Nokogiri::HTML.fragment(view.recently_added_badge(merchant).to_s).at_css('span.badge')

    assert_equal %w[badge badge-sm badge-accent], badge.classes.grep(/\Abadge/)
    assert_equal I18n.t('merchants.recently_added'), badge.text.squish
  end

  test 'should show an extra small badge of a recently added merchant' do
    merchant = FactoryBot.build(:merchant, created_at: 1.day.ago)
    badge = Nokogiri::HTML.fragment(view.recently_added_badge(merchant, size: :xs).to_s).at_css('span.badge')

    assert_includes badge.classes, 'badge-xs'
  end

  test 'should not show the badge of an older merchant' do
    assert_nil view.recently_added_badge(FactoryBot.build(:merchant, created_at: 2.months.ago))
  end

  test 'should label the last survey of a merchant' do
    merchant = FactoryBot.build(:merchant, last_survey_on: 3.months.ago)

    assert_equal 'Last check 3 months ago', view.last_survey_label(merchant)
  end

  test 'should label an unknown last survey' do
    merchant = FactoryBot.build(:merchant, last_survey_on: nil)

    assert_equal 'Last check date not specified', view.last_survey_label(merchant)
  end

  {
    monero: %w[crash-course cakewallet-monero monero-nokyc cheque],
    lightning: %w[crash-course bitcoin-nokyc cheque],
    june: %w[cheque]
  }.each do |coin, identifiers|
    test "should offer the first payment guides of #{coin}" do
      guides = view.first_payment_guides(decorate_merchant(coin))

      assert_equal identifiers, guides.pluck(:identifier)
    end
  end

  test 'should offer no first payment guide without coin' do
    assert_empty view.first_payment_guides(MerchantDecorator.new(FactoryBot.build(:merchant)))
  end

  private

  def decorate_merchant(coin)
    MerchantDecorator.new(FactoryBot.build(:merchant, coin))
  end

  def render_badge(attributes, **)
    merchant = MerchantDecorator.new(FactoryBot.build(:merchant, **attributes))

    Nokogiri::HTML.fragment(merchant_category_badge(merchant, **).to_s)
  end
end
