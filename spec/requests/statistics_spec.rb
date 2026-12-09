require 'rails_helper'

RSpec.describe 'Statistics' do
  before do
    create_list :merchant, 3, created_at: Time.current
    create_list :merchant, 2, created_at: 1.day.ago
    create_list :directory, 3
  end

  describe 'GET /stats' do
    subject! { get '/stats' }

    it { expect(response).to redirect_to statistics_en_path }
  end

  describe 'hero' do
    subject(:request_statistics) { get '/en/stats' }

    let(:hero) { response.parsed_body.at_css('.hero') }
    let(:sparkline_values) { hero.css('.chart-sparkline li').map { |point| point.text.squish } }
    let(:links) { hero.css('li a').to_h { |link| [link.text.squish, link['href']] } }

    before do
      create :merchant, :monero, country: 'FR', created_at: 1.month.ago

      request_statistics
    end

    it { expect(hero.at_css('strong').text.squish).to eq '6' }
    it { expect(hero.at_css('.badge').text.squish).to eq '+3 today, 2 yesterday' }
    it { expect(hero.at_css('.chart-sparkline polyline')).to be_present }
    it { expect(sparkline_values.last(2)).to eq ["#{I18n.l(Date.yesterday, format: :short)} : 2", "#{I18n.l(Date.current, format: :short)} : 3"] }
    it { expect(links.values).to eq [maps_en_path(coins: ['bitcoin']), maps_en_path(coins: ['monero']), maps_en_path(coins: ['june']), directories_en_path] }
    it { expect(links.keys.last).to start_with '3' }
  end

  describe 'podium of the categories' do
    subject(:request_statistics) { get '/en/stats' }

    let(:links) { response.parsed_body.css('.article-body section ol a').pluck('href') }

    before do
      create_list :merchant, 8, category: 'cafe'
      create_list :merchant, 7, category: 'restaurant'
      create_list :merchant, 6, category: 'bar'

      request_statistics
    end

    it { expect(links).to eq(%w[cafe restaurant bar].map { |category| maps_en_path(category: category) }) }
  end

  describe 'icons of the charts' do
    subject(:request_statistics) { get '/en/stats' }

    let(:labels) { response.parsed_body.css('.chart-label') }
    let(:coin_labels) { labels.select { |label| label.at_css('img') }.map { |label| label.text.squish } }
    let(:category_icons) { labels.css('use').pluck('href') }

    before do
      create :merchant, :bitcoin, :lightning_contactless, :monero, country: 'ES', category: 'restaurant'
      create :merchant, :june, country: 'FR', category: 'cafe'

      request_statistics
    end

    it { expect(coin_labels).to include('Bitcoin onchain', 'LN contactless', 'Monero', 'June', 'Bitcoin & LN') }
    it { expect(category_icons).to contain_exactly('/map/spritesheet.svg#restaurant', %r{\A/map/spritesheet.svg#}) }
  end

  %w[monero june].each do |coin|
    describe "country with a single #{coin} merchant" do
      subject(:request_statistics) { get '/en/stats' }

      let(:labels) { response.parsed_body.css('.chart-label').map { |label| label.text.squish } }
      let(:links) { response.parsed_body.css('.chart-label a').pluck('href') }

      before do
        create :merchant, coin.to_sym, country: 'JP'

        request_statistics
      end

      it { expect(labels).to include('🇯🇵 Japan') }
      it { expect(links).to include(maps_en_path(country: 'JP', coins: [coin])) }
    end
  end

  describe 'links of the charts to the map' do
    subject(:request_statistics) { get '/en/stats' }

    let(:page) { response.parsed_body }
    let(:bar_links) { page.css('.chart-bars a').to_h { |link| [link.text.squish, link['href']] } }
    let(:heatmap_links) { page.css('.chart-heatmap a').to_h { |link| [link.text.squish, link['href']] } }

    before do
      create :merchant, :bitcoin, :lightning, :lightning_contactless, country: 'ES', category: 'cafe'

      request_statistics
    end

    it { expect(heatmap_links).to include('Spain' => maps_en_path(country: 'ES'), 'Canada' => maps_en_path(country: 'CA')) }
    it { expect(bar_links).to include('Spain' => maps_en_path(country: 'ES')) }
    it { expect(bar_links.values).to include(maps_en_path(category: 'cafe')) }
    it { expect(bar_links).to include('Bitcoin onchain' => maps_en_path(coins: ['bitcoin'], onchain_only: '1')) }
    it { expect(bar_links).to include('Lightning Network' => maps_en_path(coins: ['bitcoin'])) }
    it { expect(bar_links).to include('LN contactless' => maps_en_path(coins: ['bitcoin'])) }
    it { expect(bar_links).to include('Bitcoin & LN' => maps_en_path(country: 'FR', coins: ['bitcoin'])) }
  end

  describe 'Bitcoin in the coins of the world' do
    subject(:request_statistics) { get '/en/stats' }

    let(:details) { response.parsed_body.at_css('.chart-details') }
    let(:bitcoin) { details.parent.at_css('.chart-bars li') }
    let(:detailed_bars) { details.css('li').map { |bar| bar.text.squish } }

    before do
      create :merchant, :bitcoin, :lightning, :lightning_contactless
      create :merchant, :lightning

      request_statistics
    end

    it { expect(bitcoin.at_css('.chart-label a').text.squish).to eq 'Bitcoin & LN' }
    it { expect(bitcoin.at_css('.chart-label a')['href']).to eq maps_en_path(coins: ['bitcoin']) }
    it { expect(bitcoin.at_css('.chart-bar').text.squish).to eq '2' }
    it { expect(details['open']).to be_nil }
    it { expect(detailed_bars).to eq ['Bitcoin onchain 1', 'Lightning Network 2', 'LN contactless 1'] }
  end

  describe 'Bitcoin in the coins of France' do
    subject(:request_statistics) { get '/en/stats' }

    let(:bars) { response.parsed_body.css('.chart').last.css('li').map { |bar| bar.text.squish } }

    before do
      create :merchant, :bitcoin, :lightning, :lightning_contactless, :monero, country: 'FR'
      create :merchant, :lightning, country: 'FR'
      create :merchant, :bitcoin, country: 'ES'

      request_statistics
    end

    it { expect(bars).to eq ['Bitcoin & LN 2', 'Monero 1'] }
  end

  describe 'countries with less than 3 Monero merchants' do
    subject(:request_statistics) { get '/en/stats' }

    let(:details) { response.parsed_body.at_css('.chart details') }
    let(:collapsed_labels) { details.css('.chart-label').map { |label| label.text.squish } }

    before do
      create_list :merchant, 3, :monero, country: 'FR'
      create_list :merchant, 2, :monero, country: 'JP'

      request_statistics
    end

    it { expect(collapsed_labels).to eq ['🇯🇵 Japan'] }
    it { expect(details.at_css('summary').text.squish).to eq 'Less than 3 results (1)' }
    it { expect(details['open']).to be_nil }
  end

  describe 'GET /stats/daily_merchants' do
    subject! { get '/stats/daily_merchants', params: params }

    let(:params) { { date: date } }

    context 'when date is valid' do
      let(:date) { Date.current.to_s }

      it { expect(response).to have_http_status :redirect }
    end

    context 'when date is invalid' do
      let(:date) { 'fake' }

      it { expect(response).to have_http_status :redirect }
    end

    context 'when date is missing' do
      let(:params) { {} }

      it { expect(response).to have_http_status :redirect }
    end
  end

  describe 'POST /statistics/toggle_atms' do
    subject! { post '/statistics/toggle_atms' }

    let(:params) { { include_atms: true } }

    it { expect(response).to have_http_status :ok }
  end

  TEST_LOCALES.each do |locale|
    describe "GET /#{locale}/stats" do
      subject! { get "/#{locale}/stats" }

      context 'when created_on is not present' do
        let(:created_on) { nil }

        it { expect(response).to have_http_status :ok }
      end

      context 'when created_on is present' do
        context 'when created_on is valid date in the past' do
          let(:created_on) { 3.days.ago.to_date }

          it { expect(response).to have_http_status :ok }
        end

        context 'when created_on is valid date in the future' do
          let(:created_on) { 3.days.from_now.to_date }

          it { expect(response).to have_http_status :ok }
        end

        context 'when created_on is invalid date' do
          let(:created_on) { 'fake' }

          it { expect(response).to have_http_status :ok }
        end
      end
    end

    describe "GET /#{locale}/stats/daily_merchants" do
      subject! { get "/#{locale}/stats/daily_merchants", params: params }

      let(:params) { { date: date } }

      context 'when date is valid' do
        let(:date) { Date.current.to_s }

        it { expect(response).to have_http_status :ok }
      end

      context 'when date is futur' do
        let(:date) { 3.days.from_now.to_date }

        it { expect(response).to have_http_status :ok }
      end

      context 'when date is invalid' do
        let(:date) { 'fake' }

        it { expect(response).to have_http_status :ok }
      end

      context 'when date is missing' do
        let(:params) { {} }

        it { expect(response).to have_http_status :ok }
      end
    end

    describe "GET /#{locale}/stats/daily_merchants.json" do
      subject! { get "/#{locale}/stats/daily_merchants", params: { date: Date.current.to_s }, as: :json }

      let(:merchant) { MerchantDecorator.new(Merchant.order(created_at: :desc, id: :desc).first) }

      it 'returns the merchants of the day', :aggregate_failures do
        expect(response.parsed_body.size).to eq 3
        expect(response.parsed_body.first).to eq I18n.with_locale(locale) { merchant.to_osm_map.as_json }
      end
    end
  end
end
