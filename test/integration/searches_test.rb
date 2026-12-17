require 'test_helper'

class SearchesTest < ActionDispatch::IntegrationTest
  setup do
    FactoryBot.create(:directory, name: 'Monero')
    FactoryBot.create_list(:merchant, 33, name: 'Monero')
  end

  test 'should display the second page of results' do
    get '/en/search', params: { query: 'Monero', page: 2 }

    assert_response :ok
    assert_equal '33 results', results_summary
  end

  test 'should display the first page of results with a blank page' do
    get '/en/search', params: { query: 'Monero', page: '' }

    assert_response :ok
  end

  test 'should display the second page of results as a Turbo Stream' do
    get '/en/search', params: { query: 'Monero', page: 2 }, as: :turbo_stream

    assert_response :ok
  end

  test 'should count the results for screen readers' do
    get '/en/search', params: { query: 'zzz-no-result-zzz' }

    assert_equal 'No results', results_summary
  end

  test 'should not count the results without query' do
    get '/en/search'

    assert_empty css_select('[data-research-target="summary"]')
  end

  test 'should filter the merchants by coins and country' do
    FactoryBot.create(:merchant, :monero, name: 'Berlin XMR', country: 'DE')
    FactoryBot.create(:merchant, :bitcoin, name: 'Berlin BTC', country: 'DE')
    FactoryBot.create(:merchant, :june, name: 'Berlin June', country: 'DE')
    FactoryBot.create(:merchant, :monero, name: 'Paris XMR')

    get '/en/search', params: { query: 'coins:xmr,btc country:de' }

    assert_response :ok
    assert_equal '2 results', results_summary
    assert_contains_exactly ['Berlin XMR', 'Berlin BTC'], merchant_names
  end

  test 'should list no merchant without a known coin' do
    FactoryBot.create(:merchant, :monero)

    get '/en/search', params: { query: 'coins:doge' }

    assert_response :ok
    assert_equal 'No results', results_summary
  end

  test 'should search the text among the filtered merchants' do
    FactoryBot.create(:merchant, name: 'Monero Berlin', country: 'DE')
    FactoryBot.create(:merchant, name: 'Bakery Berlin', country: 'DE')

    get '/en/search', params: { query: 'Monero country:DE' }

    assert_response :ok
    assert_equal ['Monero Berlin'], merchant_names
  end

  private

  def results_summary
    css_select('[data-research-target="summary"]').sole.text.squish
  end

  def merchant_names
    # The category badge is also in semibold.
    css_select('a[href^="/en/merchants/"] .font-semibold.text-md').map { it.text.squish }
  end
end
