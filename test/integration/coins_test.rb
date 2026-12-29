require 'test_helper'

class CoinsTest < ActionDispatch::IntegrationTest
  test 'should redirect the HTML coin to the home page' do
    get '/en/coins/monero'

    assert_redirected_to root_en_path
  end

  {
    'all the coins by default' => ['monero', nil, 'silver', 'june'],
    'the coins of the page only' => ['monero', %w[monero bitcoin], 'bitcoin', 'bitcoin'],
    'the coins of the page in their order' => ['bitcoin', %w[monero bitcoin gold], 'monero', 'gold']
  }.each do |description, (coin, among, previous_coin, next_coin)|
    test "should browse #{description}" do
      get "/en/coins/#{coin}", params: { among: among }.compact, as: :turbo_stream

      assert_browse_link '#coin_modal_previous', previous_coin, among
      assert_browse_link '#coin_modal_next', next_coin, among
    end
  end

  {
    'a coin alone on its page' => %w[monero],
    'a coin missing from the list' => %w[bitcoin gold]
  }.each do |description, among|
    test "should not browse from #{description}" do
      get '/en/coins/monero', params: { among: among }, as: :turbo_stream

      assert_select 'turbo-stream[action="update"][target="modal"]'
      assert_select '#coin_modal_navigation', count: 0
    end
  end

  test 'should only replace the content of the open modal when browsing' do
    get '/en/coins/june', params: { browse: 1 }, as: :turbo_stream

    %w[coin_modal_title coin_modal_details coin_modal_navigation].each do |target|
      assert_select %(turbo-stream[action="replace"][target="#{target}"])
    end
    assert_select 'turbo-stream[target="modal"]', count: 0
  end

  test 'should browse the coins of the merchant from its page' do
    merchant = FactoryBot.create(:merchant, :monero, :bitcoin)

    get "/en/merchants/#{merchant.to_param}"

    assert_select 'a[href=?]', coin_en_path(id: 'monero', among: %w[monero bitcoin])
  end

  test 'should render the Lightning companion app coin in its modal' do
    get '/en/coins/bitcoin-lightning-network-companion-app', as: :turbo_stream

    assert_response :ok
    assert_includes response.body, 'logo-lightning_companion_app'
    assert_includes response.body, 'companion app'
  end

  private

  def assert_browse_link(selector, coin, among)
    assert_select "#{selector}[href=?]", coin_en_path(id: coin, among: among, browse: 1)
  end
end
