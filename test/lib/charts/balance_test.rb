require 'test_helper'

module Charts
  class BalanceTest < ActiveSupport::TestCase
    test 'should give the gains and the losses the same scale' do
      balance = Balance.new([['Nov', 30, 10], ['Dec', 15, 0]])

      assert_in_delta 0.75, balance.gain_share
      assert_equal([[0.75, 0.25], [0.375, 0.0]], balance.columns.map { [it.gain_ratio, it.loss_ratio] })
    end

    test 'should be empty without any gain nor loss' do
      assert_empty Balance.new([['Dec', 0, 0]])
      assert_empty Balance.new([])
    end
  end
end
