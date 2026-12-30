require 'test_helper'

class StatisticsTest < ActionDispatch::IntegrationTest
  setup do
    FactoryBot.create_list(:merchant, 3, created_at: Time.current)
    FactoryBot.create_list(:merchant, 2, created_at: 1.day.ago)
    FactoryBot.create_list(:directory, 3)
  end

  test 'should count the merchants in the hero' do
    FactoryBot.create(:merchant, :monero, country: 'FR', created_at: 1.month.ago)

    get '/en/stats'

    assert_equal '6', hero.at_css('strong').text.squish
    assert_equal '+3 today, 2 yesterday', hero.at_css('.badge').text.squish
  end

  test 'should draw the new merchants of each day in the hero' do
    get '/en/stats'

    sparkline_values = texts(hero.css('.chart-sparkline li'))

    assert hero.at_css('.chart-sparkline polyline')
    assert_equal ["#{I18n.l(Date.yesterday, format: :short)} : 2", "#{I18n.l(Date.current, format: :short)} : 3"],
                 sparkline_values.last(2)
  end

  test 'should link the hero to the map of each coin and to the directories' do
    get '/en/stats'

    links = hero.css('li a').to_h { [it.text.squish, it['href']] }

    assert_equal [maps_en_path(coins: ['bitcoin']), maps_en_path(coins: ['monero']), maps_en_path(coins: ['june']),
                  directories_en_path], links.values
    assert_operator links.keys.last, :start_with?, '3'
  end

  test 'should link the podium of the categories to the map' do
    FactoryBot.create_list(:merchant, 8, category: 'cafe')
    FactoryBot.create_list(:merchant, 7, category: 'restaurant')
    FactoryBot.create_list(:merchant, 6, category: 'bar')

    get '/en/stats'

    links = page.css('.article-body section ol a').pluck('href')

    assert_equal(%w[cafe restaurant bar].map { maps_en_path(category: it) }, links)
  end

  test 'should show the icon of the coins and the categories in the charts' do
    FactoryBot.create(:merchant, :bitcoin, :lightning_contactless, :monero, country: 'ES', category: 'restaurant')
    FactoryBot.create(:merchant, :june, country: 'FR', category: 'cafe')

    get '/en/stats'

    labels = page.css('.chart-label')
    coin_labels = texts(labels.select { it.at_css('img') })
    category_icons = labels.css('use').pluck('href')

    ['Bitcoin onchain', 'LN contactless', 'Monero', 'June', 'Bitcoin & LN'].each do |label|
      assert_includes coin_labels, label
    end
    assert_equal 2, category_icons.size
    assert_includes category_icons, '/map/spritesheet.svg#restaurant'
    assert(category_icons.all? { it.start_with?('/map/spritesheet.svg#') })
  end

  %w[monero june].each do |coin|
    test "should link a country with a single #{coin} merchant to its map" do
      FactoryBot.create(:merchant, coin.to_sym, country: 'JP')

      get '/en/stats'

      assert_includes texts(page.css('.chart-label')), '🇯🇵 Japan'
      assert_includes page.css('.chart-label a').pluck('href'), maps_en_path(country: 'JP', coins: [coin])
    end
  end

  test 'should link the countries of the heatmap to the map' do
    FactoryBot.create(:merchant, :bitcoin, :lightning, :lightning_contactless, country: 'ES', category: 'cafe')

    get '/en/stats'

    heatmap_links = page.css('.chart-heatmap a').to_h { [it.text.squish, it['href']] }

    assert_equal maps_en_path(country: 'ES'), heatmap_links['Spain']
    assert_equal maps_en_path(country: 'CA'), heatmap_links['Canada']
  end

  test 'should link the bars of the charts to the map' do
    FactoryBot.create(:merchant, :bitcoin, :lightning, :lightning_contactless, country: 'ES', category: 'cafe')

    get '/en/stats'

    bar_links = page.css('.chart-bars a').to_h { [it.text.squish, it['href']] }

    assert_includes bar_links.values, maps_en_path(category: 'cafe')
    {
      'Spain' => maps_en_path(country: 'ES'),
      'Bitcoin onchain' => maps_en_path(coins: ['bitcoin'], onchain_only: '1'),
      'Lightning Network' => maps_en_path(coins: ['bitcoin']),
      'LN contactless' => maps_en_path(coins: ['bitcoin']),
      'Bitcoin & LN' => maps_en_path(country: 'FR', coins: ['bitcoin'])
    }.each do |label, path|
      assert_equal path, bar_links[label], label
    end
  end

  test 'should group the Bitcoin payments in the coins of the world' do
    FactoryBot.create(:merchant, :bitcoin, :lightning, :lightning_contactless)
    FactoryBot.create(:merchant, :lightning)
    FactoryBot.create(:merchant, :lightning_companion_app)

    get '/en/stats'

    details = page.at_css('.chart-details')
    bitcoin = details.parent.at_css('.chart-bars li')

    assert_equal 'Bitcoin & LN', bitcoin.at_css('.chart-label a').text.squish
    assert_equal maps_en_path(coins: ['bitcoin']), bitcoin.at_css('.chart-label a')['href']
    assert_equal '3', bitcoin.at_css('.chart-bar').text.squish
    assert_nil details['open']
    assert_equal ['Bitcoin onchain 1', 'Lightning Network 3', 'LN companion app 1', 'LN contactless 1'],
                 texts(details.css('li'))
  end

  test 'should group the Bitcoin payments in the coins of France' do
    FactoryBot.create(:merchant, :bitcoin, :lightning, :lightning_contactless, :monero, country: 'FR')
    FactoryBot.create(:merchant, :lightning, country: 'FR')
    FactoryBot.create(:merchant, :bitcoin, country: 'ES')

    get '/en/stats'

    assert_equal ['Bitcoin & LN 2', 'Monero 1'], texts(page.css('.chart').last.css('li'))
  end

  test 'should collapse the countries with less than 3 Monero merchants' do
    FactoryBot.create_list(:merchant, 3, :monero, country: 'FR')
    FactoryBot.create_list(:merchant, 2, :monero, country: 'JP')

    get '/en/stats'

    details = page.at_css('.chart details')

    assert_equal ['🇯🇵 Japan'], texts(details.css('.chart-label'))
    assert_equal 'Less than 3 results (1)', details.at_css('summary').text.squish
    assert_nil details['open']
  end

  {
    'at a past date' => 3.days.ago.to_date,
    'at a future date' => 3.days.from_now.to_date,
    'at an invalid date' => 'fake'
  }.each do |description, created_on|
    test "should display the statistics #{description}" do
      get '/en/stats', params: { created_on: created_on }

      assert_response :ok
    end
  end

  {
    'at a future date' => 3.days.from_now.to_date,
    'at an invalid date' => 'fake'
  }.each do |description, date|
    test "should display the merchants of the day #{description}" do
      get '/en/stats/daily_merchants', params: { date: date }

      assert_response :ok
    end
  end

  test 'should show the category of the merchants of the day with its icon' do
    get '/en/stats/daily_merchants', params: { date: Date.current.to_s }

    assert_select 'tbody .badge svg use[href="/map/spritesheet.svg#shop"]', count: 3
    assert_select 'tbody .badge', text: /Bakery/, count: 3
  end

  test 'should only list the merchants of the given day as JSON' do
    get '/en/stats/daily_merchants', params: { date: Date.yesterday.to_s }, as: :json

    assert_equal 2, response.parsed_body.size
  end

  %w[/en/stats?created_on /en/stats/daily_merchants?date].each do |path|
    test "should ignore a date which is too long in #{path}" do
      get "#{path}=#{'1' * 200}"

      assert_response :ok
    end
  end

  test 'should include the ATMs from the initial HTML parameter' do
    FactoryBot.create(:merchant, category: 'atm')

    get '/en/stats', params: { include_atms: '1' }

    assert_select '#atm_input[checked]'
    assert_equal '6', hero.at_css('strong').text.squish
  end

  test 'should remember whether to include the ATMs' do
    post '/statistics/toggle_atms', params: { include_atms: 'true' }

    assert_response :ok
    assert_same true, session[:include_atms]
  end

  test 'should cast a false ATM preference before storing it' do
    post '/statistics/toggle_atms', params: { include_atms: '0' }

    assert_response :ok
    assert_same false, session[:include_atms]
  end

  test 'should cast an oversized ATM preference before storing it' do
    post '/statistics/toggle_atms', params: { include_atms: '1' * 5000 }

    assert_response :ok
    assert_same true, session[:include_atms]
  end

  private

  def page
    response.parsed_body
  end

  def hero
    page.at_css('.hero')
  end

  def texts(nodes)
    nodes.map { it.text.squish }
  end
end
