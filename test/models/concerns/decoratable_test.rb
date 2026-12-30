require 'test_helper'

class DecoratableTest < ActiveSupport::TestCase
  test 'should decorate only the records of a relation, in its order' do
    FactoryBot.create(:merchant, name: 'Bakery', country: 'FR')
    FactoryBot.create(:merchant, name: 'Butcher', country: 'FR')
    FactoryBot.create(:merchant, name: 'Brewery', country: 'DE')

    merchants = Merchant.where(country: 'FR').order(name_en: :desc).decorated

    assert_equal [MerchantDecorator], merchants.map(&:class).uniq
    assert_equal %w[Butcher Bakery], merchants.map(&:name)
  end

  test 'should decorate no record of an empty relation' do
    FactoryBot.create(:merchant)

    assert_empty Merchant.none.decorated
  end
end
