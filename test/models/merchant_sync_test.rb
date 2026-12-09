require 'test_helper'

class MerchantSyncTest < ActiveSupport::TestCase
  test 'should match the previous updated merchants by id' do
    merchant_sync = MerchantSync.new(
      payload_before_updated_merchants: [{ 'id' => 'node/2', 'v' => 1 }],
      payload_updated_merchants: [{ 'id' => 'node/1', 'v' => 2 }, { 'id' => 'node/2', 'v' => 2 }]
    )

    assert_equal [nil, { 'id' => 'node/2', 'v' => 1 }], merchant_sync.previous_updated_merchants
  end

  test 'should keep the previous payload when it is not a list of features' do
    merchant_sync = MerchantSync.new(
      payload_before_updated_merchants: { 'foo' => 'bar' },
      payload_updated_merchants: { 'foo' => 'bar2' }
    )

    assert_equal({ 'foo' => 'bar' }, merchant_sync.previous_updated_merchants)
  end
end
