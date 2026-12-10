require 'test_helper'

module Questions
  class BuildServicesTest < ActiveSupport::TestCase
    {
      'zero_knowledge' => %i[debank privacy anonymous inflation messaging social_network help accounting],
      'beginner' => %i[debank privacy anonymous inflation messaging social_network help accounting],
      'intermediate' => %i[buy_btc buy_xmr convert spend kitty accounting],
      'expert' => %i[buy_no_kyc node tor_ipfs]
    }.each do |level, services|
      test "should list the services of the #{level} level" do
        assert_equal services, BuildServices.call(level).map(&:last)
      end
    end

    ['fake', nil].each do |level|
      test "should list no service for the level #{level.inspect}" do
        assert_empty BuildServices.call(level)
      end
    end

    test 'should translate the labels of the services' do
      labels = I18n.with_locale(:en) { BuildServices.call('expert').map(&:first) }

      assert_equal I18n.t(%i[buy_no_kyc node tor_ipfs], scope: %i[questions fetch_services], locale: :en), labels
    end
  end
end
