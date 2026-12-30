require 'test_helper'

class CoinWalletsTest < ActionDispatch::IntegrationTest
  %i[bitcoin monero june lightning].each do |coin|
    test "should display a #{coin} wallet" do
      coin_wallet = FactoryBot.create(:coin_wallet, coin)

      get "/en/coin_wallets/#{coin_wallet.id}", as: :turbo_stream

      assert_response :ok
      assert_select 'turbo-stream[action="update"][target="modal"]'
      assert_select 'svg[shape-rendering="crispEdges"]'

      content = css_select('turbo-stream[target="modal"]').text.squish

      assert_includes content, coin_wallet.walletable.name
      assert_includes content, coin_wallet.public_address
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
