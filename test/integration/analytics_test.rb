require 'test_helper'

class AnalyticsTest < ActionDispatch::IntegrationTest
  # From TEST-NET-3 (RFC 5737), reserved for the documentation: nobody uses it.
  IP = '203.0.113.4'.freeze
  OTHER_IP = '203.0.113.5'.freeze

  setup do
    # Defines `request.is_crawler?`: the middleware is only used by the
    # application when the analytics are enabled at boot.
    Rack::CrawlerDetect.new(nil)

    @original_cache = Rails.cache
    Rails.cache = ActiveSupport::Cache::MemoryStore.new
  end

  teardown { Rails.cache = @original_cache }

  test 'should record a page once an hour for an IP' do
    assert_equal(1, count_records { 2.times { visit_page '/en/faq' } })
  end

  test 'should record the page again after an hour' do
    calls = count_records do
      visit_page '/en/faq'
      travel(61.minutes) { visit_page '/en/faq' }
    end

    assert_equal 2, calls
  end

  test 'should record each page and each IP' do
    calls = count_records do
      visit_page '/en/faq'
      visit_page '/en/risks'
      visit_page '/en/faq', ip: OTHER_IP
    end

    assert_equal 3, calls
  end

  test 'should not store the IP' do
    keys = []
    spy = lambda do |original, key, *args, **options|
      keys << key
      original.call(key, *args, **options)
    end

    stub_method(Rails.cache, :write, spy) { count_records { visit_page '/en/faq' } }

    visit_keys = keys.grep(/\Apage_visit:/)

    assert_equal 1, visit_keys.size
    assert_match(/\Apage_visit:\h{64}\z/, visit_keys.first)
  end

  test 'should not record a Turbo Frame' do
    assert_equal(0, count_records { visit_page '/en/faq', headers: { 'Turbo-Frame' => 'comments_wrapper' } })
  end

  test 'should not record a page prefetched by the browser' do
    assert_equal(0, count_records { visit_page '/en/faq', headers: { 'Sec-Purpose' => 'prefetch;prerender' } })
  end

  test 'should not record a HEAD request' do
    assert_equal(0, count_records { head '/en/faq', env: request_env(IP) })
  end

  private

  def count_records(&)
    with_feature(:analytics, true) do
      count_calls(ActiveAnalytics, :record_request, &)
    end
  end

  def visit_page(path, ip: IP, headers: {})
    get path, headers: headers, env: request_env(ip)

    assert_response :ok
  end

  def request_env(ip)
    { 'REMOTE_ADDR' => ip, 'rack.crawler_detect' => { is_crawler: false } }
  end
end
