require 'test_helper'

module Maps
  class FeedTest < ActionDispatch::IntegrationTest
    test 'should list the filtered merchants in an Atom feed, the latest added first' do
      old = FactoryBot.create(:merchant, :monero, created_at: 2.days.ago)
      recent = FactoryBot.create(:merchant, :monero, created_at: 1.day.ago)
      FactoryBot.create(:merchant, :bitcoin)

      get '/en/map/merchants.atom', params: { coins: ['monero'] }

      assert_equal 'application/atom+xml', response.media_type
      titles = feed_entries.map { it.at('title').text }

      assert_equal [recent, old].map(&:name), titles
    end

    test 'should link each merchant of the feed to its page with its description' do
      merchant = MerchantDecorator.new(FactoryBot.create(:merchant))

      get '/en/map/merchants.atom'

      entry = feed_entries.first

      assert_equal "http://www.example.com/en/merchants/#{merchant.to_param}", entry.at('link')['href']
      assert_equal merchant.meta_description, entry.at('summary').text
    end

    test 'should keep the filters in the id of the feed and in its link to the map' do
      get '/en/map/merchants.atom', params: { country: 'FR', category: 'all', search: '', display: 'table' }

      feed = feed_document.at('feed')

      assert_equal 'http://www.example.com/en/map/merchants.atom?country=FR', feed.at('> id').text
      assert_equal 'http://www.example.com/en/map?country=FR', feed.at('> link[rel="alternate"]')['href']
    end

    test 'should not limit the rate of the feed, polled by the readers' do
      stub_method(Rails.cache, :increment, ->(*) { 11 }) { get '/en/map/merchants.atom' }

      assert_response :ok

      stub_method(Rails.cache, :increment, ->(*) { 11 }) { get '/en/map/merchants.gpx' }

      assert_response :too_many_requests
    end

    test 'should offer the feed of the filtered merchants from the map, without the useless params' do
      get '/en/map', params: {
        coins: ['monero', ''], search: '', delivery: '0',
        display: 'table', order_by_survey: '1', open_now: '1', recently_added: '1'
      }

      feed_url = '/en/map/merchants.atom?coins%5B%5D=monero'

      assert_select %(#map_popover a#merchants_feed[type="application/atom+xml"][href="#{feed_url}"])
      assert_select %(link[rel="alternate"][type="application/atom+xml"][href="http://www.example.com#{feed_url}"])
    end

    private

    def feed_entries
      feed_document.css('feed > entry')
    end

    def feed_document
      Nokogiri::XML(response.body).remove_namespaces!
    end
  end
end
