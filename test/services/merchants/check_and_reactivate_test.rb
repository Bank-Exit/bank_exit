require 'test_helper'

module Merchants
  class CheckAndReactivateTest < ActiveSupport::TestCase
    test 'should reactivate the deleted merchants which are back in the GeoJSON' do
      deleted_merchant = FactoryBot.create(:merchant, :deleted, identifier: '123456789')
      other_deleted_merchant = FactoryBot.create(:merchant, :deleted, identifier: '987654321')
      available_merchant = FactoryBot.create(:merchant, identifier: 'abcdefghi')

      CheckAndReactivate.call(['node/123456789', 'node/abcdefghi'])

      assert_predicate deleted_merchant.reload, :available?
      assert_not_predicate other_deleted_merchant.reload, :available?
      assert_predicate available_merchant.reload, :available?
    end
  end
end
