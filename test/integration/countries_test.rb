require 'test_helper'

class CountriesTest < ActionDispatch::IntegrationTest
  test 'should list the countries of the available merchants' do
    FactoryBot.create_list(:merchant, 2, country: 'FR')
    FactoryBot.create(:merchant, country: 'CH')
    FactoryBot.create(:merchant, country: 'BE', deleted_at: Time.current)

    get '/en/countries'

    assert_response :ok
    assert_select 'a[href="/en/countries/fr"]', text: /2/
    assert_select 'a[href="/en/countries/ch"]', text: /1/
    assert_select 'a[href="/en/countries/be"]', count: 0
  end

  test 'should group the countries by continent, the most merchants first' do
    FactoryBot.create(:merchant, country: 'FR')
    FactoryBot.create_list(:merchant, 2, country: 'BR')

    get '/en/countries'

    continents = css_select('main section h2').map { it.text.squish }

    assert_equal ['South America', 'Europe'], continents
  end

  test 'should list the merchants of a country' do
    merchant = FactoryBot.create(:merchant, country: 'FR')
    other_merchant = FactoryBot.create(:merchant, country: 'CH')

    get '/en/countries/fr'

    assert_response :ok
    assert_select 'h1', text: /France/
    assert_select %(a[href="/en/merchants/#{merchant.to_param}"])
    assert_select %(a[href="/en/merchants/#{other_merchant.to_param}"]), count: 0
    assert_select 'a[href^="/en/map?country=FR"]'
  end

  test 'should count the merchants of each coin accepted in a country' do
    FactoryBot.create(:merchant, :monero, country: 'FR')
    FactoryBot.create(:merchant, :june, country: 'CH')

    get '/en/countries/fr'

    assert_select 'li.badge', text: /Monero/
    assert_select 'li.badge', text: /June/, count: 0
  end

  test 'should describe the breadcrumb of the countries in structured data' do
    FactoryBot.create(:merchant, country: 'FR')

    get '/en/countries'

    assert_equal 'http://www.example.com/en/countries',
                 structured_data('BreadcrumbList')['itemListElement'].last.dig('item', 'url')
  end

  test 'should list the merchants of a country in structured data' do
    merchant = FactoryBot.create(:merchant, country: 'FR')

    get '/en/countries/fr'

    assert_equal 'http://www.example.com/en/countries/fr',
                 structured_data('BreadcrumbList')['itemListElement'].last.dig('item', 'url')
    assert_equal ["http://www.example.com/en/merchants/#{merchant.to_param}"],
                 structured_data('ItemList')['itemListElement'].pluck('url')
  end

  test 'should not index a country with too few merchants' do
    FactoryBot.create(:merchant, country: 'CH')

    get '/en/countries/ch'

    assert_response :ok
    assert_select 'meta[name="robots"][content*="noindex"]'
  end

  test 'should index a country with enough merchants and link its neighbors' do
    FactoryBot.create_list(:merchant, Merchant::COUNTRY_PAGE_MIN_MERCHANTS, country: 'FR')
    FactoryBot.create_list(:merchant, Merchant::COUNTRY_PAGE_MIN_MERCHANTS, country: 'BE')
    FactoryBot.create_list(:merchant, Merchant::COUNTRY_PAGE_MIN_MERCHANTS, country: 'BR')

    get '/en/countries/fr'

    assert_select 'meta[name="robots"][content*="noindex"]', count: 0
    assert_select 'a[href="/en/countries/be"]'
    assert_select 'a[href="/en/countries/br"]', count: 0
  end

  test 'should not show a country without merchant' do
    FactoryBot.create(:merchant, country: 'FR', deleted_at: Time.current)

    get '/en/countries/fr'

    assert_response :not_found
  end

  test 'should not show an unknown country' do
    get '/en/countries/zz'

    assert_response :not_found
  end

  private

  def structured_data(type)
    css_select('script[type="application/ld+json"]')
      .map { JSON.parse(it.text) }
      .find { it['@type'] == type }
  end
end
