require 'test_helper'

module Questions
  class BuildResponseTest < ActiveSupport::TestCase
    test 'should suggest the tutorial covering the service' do
      assert_equal({ tutorial: 'bitcoin-nokyc' }, BuildResponse.call('company', 'intermediate', 'buy_btc'))
    end

    test 'should suggest nothing when no tutorial covers the service' do
      assert_empty BuildResponse.call('company', 'intermediate', 'convert')
    end

    { 'the service' => ['intermediate', nil], 'the level' => [nil, 'buy_btc'] }.each do |missing, (level, service)|
      test "should redirect to the home page without #{missing}" do
        assert_equal({ redirect: :root }, BuildResponse.call('company', level, service))
      end
    end

    test 'should redirect to the home page without profile' do
      assert_equal({ redirect: :root }, BuildResponse.call(nil, 'intermediate', 'buy_btc'))
    end
  end
end
