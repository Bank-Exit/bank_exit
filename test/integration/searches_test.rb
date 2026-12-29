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
    get '/en/search', params: { query: 'foobar' }

    assert_equal 'No results', results_summary
  end

  test 'should show the total above several kinds of results' do
    get '/en/search', params: { query: 'Monero' }

    assert_select '[data-research-target="summary"]:not(.sr-only)', text: /results/
    assert_select '[data-research-target="summary"] strong.text-primary', text: /\A\d+\z/
  end

  test 'should only read the total of a single kind of results' do
    get '/en/search', params: { query: 'country:FR' }

    assert_select '[data-research-target="summary"].sr-only', text: /results/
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

  test 'should show the companion app logo only in the results of a companion app merchant' do
    FactoryBot.create(:merchant, :lightning_companion_app, name: 'Berlin LN')

    get '/en/search', params: { query: 'Berlin LN' }

    logos = css_select('a[href^="/en/merchants/"] img').pluck('src').grep(/logo-lightning/)

    assert_equal 1, logos.size
    assert_includes logos.sole, 'logo-lightning_companion_app'
  end

  test 'should list no merchant without a known coin' do
    FactoryBot.create(:merchant, :monero)

    get '/en/search', params: { query: 'coins:doge' }

    assert_response :ok
    assert_equal 'No merchant for these filters. Remove one to widen the search.', results_summary
  end

  test 'should filter the merchants by state' do
    FactoryBot.create(:merchant, name: 'Berlin New', country: 'DE', delivery: true)
    FactoryBot.create(:merchant, name: 'Berlin Old', country: 'DE', delivery: true, created_at: 1.year.ago)
    FactoryBot.create(:merchant, name: 'Berlin Shop', country: 'DE')

    get '/en/search', params: { query: 'country:DE is:new,delivery' }

    assert_equal ['Berlin New'], merchant_names
  end

  test 'should link to the map with the filters of the merchants' do
    get '/en/search', params: { query: 'Monero country:FR' }

    href = css_select('[data-map-link] a').sole['href']

    assert_equal '/en/map', URI(href).path
    assert_equal(
      { 'search' => 'Monero', 'country' => 'FR' },
      Rack::Utils.parse_nested_query(URI(href).query)
    )
  end

  test 'should open the map with the filters of the search' do
    get '/en/search/map', params: { query: 'bio coins:xmr is:open' }

    assert_redirected_to '/en/map?coins%5B%5D=monero&open_now=1&search=bio'
  end

  test 'should open the map without the filters without value' do
    get '/en/search/map', params: { query: 'continent: category:wood' }

    assert_redirected_to '/en/map?category=wood'
  end

  test 'should list the merchants of several countries instead of the map' do
    get '/en/search/map', params: { query: 'country:FR,BE' }

    assert_redirected_to '/en/search?query=country%3AFR%2CBE'
  end

  test 'should add the filters of the hint to the search field' do
    get '/en/search'

    keys = css_select('#search_filters_hint button').pluck('data-search-filters-key-param')

    assert_equal MerchantSearchQuery::FILTER_KEYS.sort, keys.sort
    assert_select '#search_filters_hint button[aria-label="Add the country filter"]'
  end

  test 'should send the search field to the map' do
    get '/en/search'

    assert_select 'form#research[action="/en/search/map"] input[name="query"]'
  end

  test 'should not link to the map without filter' do
    get '/en/search', params: { query: 'Monero' }

    assert_empty css_select('[data-map-link] a')
  end

  test 'should list no merchant without a known state' do
    get '/en/search', params: { query: 'is:closed' }

    assert_equal 'No merchant for these filters. Remove one to widen the search.', results_summary
  end

  test 'should suggest removing a filter without result' do
    get '/en/search', params: { query: 'country:DE' }

    assert_select 'nav p', text: 'No merchant for these filters'
    assert_select 'nav p', text: 'Remove one to widen the search.'
  end

  test 'should name the results and title their sections' do
    get '/en/search', params: { query: 'Monero' }

    assert_select 'nav[aria-label="Search results"] h2', minimum: 2
  end

  test 'should name the search modal and describe its filters' do
    get '/en/search'

    assert_select 'dialog#search_modal[aria-label="Search"]'
    assert_select 'input[aria-describedby="search_filters_hint"]'
    assert_select '#search_filters_hint', text: /Filter the merchants/
  end

  test 'should suggest no filter to remove without result of a text' do
    get '/en/search', params: { query: 'foobar' }

    assert_select 'nav p', text: 'There are no results'
  end

  test 'should truncate the description before highlighting it' do
    # Highlighted first, the description was cut in its `<mark>` tag.
    FactoryBot.create(:merchant, name: 'Long', description: "#{'a' * 95} Longer")

    get '/en/search', params: { query: 'Long' }

    assert_select 'nav p', text: "#{'a' * 95} L..."
  end

  test 'should search the text among the filtered merchants' do
    FactoryBot.create(:merchant, name: 'Monero Berlin', country: 'DE')
    FactoryBot.create(:merchant, name: 'Bakery Berlin', country: 'DE')

    get '/en/search', params: { query: 'Monero country:DE' }

    assert_response :ok
    assert_equal ['Monero Berlin'], merchant_names
  end

  test 'should suggest the filters values of the available merchants' do
    FactoryBot.create(:merchant, country: 'DE', category: 'cafe')
    FactoryBot.create(:merchant, country: 'BE', category: 'pharmacy', deleted_at: Time.current)

    get '/en/search/filters'

    assert_response :ok

    filters = response.parsed_body

    assert_equal %w[France Germany], filters['country'].pluck('label')
    assert_equal %w[FR DE], filters['country'].pluck('value')
    assert_equal %w[Bakery Café], filters['category'].pluck('label')
  end

  test 'should suggest every continent, coin and state' do
    get '/en/search/filters'

    filters = response.parsed_body

    assert_includes filters['continent'], { 'value' => 'EU', 'label' => 'Europe' }
    assert_includes filters['coins'], { 'value' => 'monero', 'label' => 'Monero', 'aliases' => ['xmr'] }
    assert_equal %w[open new delivery nokyc onchain], filters['is'].pluck('value')
  end

  test 'should suggest the filters values in the locale of the page' do
    FactoryBot.create(:merchant, country: 'DE')

    get '/fr/search/filters'

    assert_equal %w[Allemagne France], response.parsed_body['country'].pluck('label')
    assert_equal ['Boulangerie'], response.parsed_body['category'].pluck('label')
  end

  private

  def results_summary
    css_select('[data-research-target="summary"]').sole.text.squish
  end

  def merchant_names
    css_select('a[href^="/en/merchants/"] .font-semibold:not(.badge)').map { it.text.squish }
  end
end
