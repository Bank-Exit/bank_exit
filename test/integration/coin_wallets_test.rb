require 'test_helper'

class CoinWalletsTest < ActionDispatch::IntegrationTest
  %i[bitcoin monero june lightning].each do |coin|
    test "should display a #{coin} wallet" do
      get "/en/coin_wallets/#{FactoryBot.create(:coin_wallet, coin).id}", as: :turbo_stream

      assert_response :ok
    end
  end

  test 'should not display a disabled wallet' do
    get "/en/coin_wallets/#{FactoryBot.create(:coin_wallet, enabled: false).id}", as: :turbo_stream

    assert_response :not_found
  end

  test 'should not display the wallet of a disabled directory' do
    coin_wallet = FactoryBot.create(:coin_wallet, walletable: FactoryBot.create(:directory, enabled: false))

    get "/en/coin_wallets/#{coin_wallet.id}", as: :turbo_stream

    assert_response :not_found
  end

  test 'should redirect the HTML wallet to its directory' do
    coin_wallet = FactoryBot.create(:coin_wallet)

    get "/en/coin_wallets/#{coin_wallet.id}"

    assert_redirected_to "/en/directory/#{coin_wallet.walletable.to_param}"
  end
end
