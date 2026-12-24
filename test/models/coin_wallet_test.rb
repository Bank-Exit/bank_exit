require 'test_helper'

class CoinWalletTest < ActiveSupport::TestCase
  test 'should define its coins as an enum' do
    assert_matches define_enum_for(:coin).with_values(%w[bitcoin monero june lightning]), CoinWallet.new
  end

  {
    bitcoin: %w[
      bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8fq5l
      1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa
      bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqzk5jj0
    ],
    monero: %w[48dHfnvZ1NYJNTFJzUp3JQkFqSoKZVGkWKUHdMvymCK2Dq7tHnHL5MF9ZGBWzHjz9Xk4h5yDCXg8eYfFsn1zzTfA4BbLfrL],
    lightning: %w[lnbc1pvjluezsp5unf89f6zjvqctj7krs9e0gszgr9v],
    june: %w[6kUoMgMZzptzKq5VTTK1FhzZkqPVDqZyopbK35aHY7ft FTFfEFSH3GkdsfUeVkRtku4ZbDqUyBCfgzCUepRhVaPv]
  }.each do |coin, addresses|
    test "should accept a valid or blank #{coin} address" do
      assert_matches allow_values(*addresses, '', nil).for(:public_address),
                     FactoryBot.build_stubbed(:coin_wallet, coin)
    end

    test "should reject an invalid #{coin} address" do
      assert_not_matches allow_value('foobar').for(:public_address), FactoryBot.build_stubbed(:coin_wallet, coin)
    end

    test "should reject the #{coin} addresses for the other coins" do
      CoinWallet.coins.keys.without(coin.to_s).each do |other_coin|
        assert_not_matches allow_values(*addresses).for(:public_address),
                           FactoryBot.build_stubbed(:coin_wallet, other_coin.to_sym)
      end
    end
  end

  test 'should reject a truncated Taproot address' do
    address = 'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqzk5jj0'

    assert_not_matches allow_values(address.chop, address.first(42)).for(:public_address),
                       FactoryBot.build_stubbed(:coin_wallet, :bitcoin)
  end
end
