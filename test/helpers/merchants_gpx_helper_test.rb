require 'test_helper'

class MerchantsGPXHelperTest < ActionView::TestCase
  {
    %i[monero] => '🟠',
    %i[bitcoin] => '🟡',
    %i[june] => '🌀',
    %i[bitcoin lightning monero june] => '🟠 🟡 🌀'
  }.each do |traits, icon|
    test "should give the icon of a #{traits.join(', ')} merchant" do
      assert_equal icon, merchant_icon(FactoryBot.build(:merchant, *traits))
    end
  end

  test 'should describe a merchant with its contacts' do
    merchant = FactoryBot.build(:merchant, :bitcoin, :lightning, :monero, :june, :with_all_contacts)

    assert_includes merchant_description(merchant), 'https://francelibre.tv'
  end

  test 'should ignore the blank filters in the metadata title' do
    travel_to Date.new(2025, 8, 31)

    assert_equal 'Merchants - 2025-08-31 🚀', merchant_metadata_title([], '', '', '', '')
  end

  test 'should build the URL of a merchant page' do
    merchant = FactoryBot.build(
      :merchant, identifier: '123', original_identifier: 'way/123', name: 'My Shop'
    )

    assert_equal merchant_url('123~-my-shop'), merchant_page_url_builder.call(merchant)
  end

  test 'should label the merchant categories' do
    labels = merchant_category_labels

    assert_equal 'Restaurant', labels['restaurant']
    assert_equal I18n.t('unknown'), labels[nil]
  end
end
