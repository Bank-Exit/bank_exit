require 'test_helper'

class SecureCacheStoreTest < ActiveSupport::TestCase
  # From TEST-NET-3 (RFC 5737), reserved for the documentation: nobody uses it.
  IP = '203.0.113.4'.freeze

  setup do
    @store = ActiveSupport::Cache::MemoryStore.new
    @cache = SecureCacheStore.new(@store, { expiration: 10.minutes })
  end

  test 'should forget a query after its expiration' do
    @cache.write(IP, 'Paris')

    travel 11.minutes do
      assert_nil @cache.read(IP)
    end
  end

  test 'should read a written query' do
    @cache.write(IP, 'Paris')

    assert_equal 'Paris', @cache.read(IP)
  end

  test 'should remove a query' do
    @cache.write(IP, 'Paris')
    @cache.remove(IP)

    assert_nil @cache.read(IP)
  end

  test 'should not store the query nor its plain hash in the key' do
    @cache.write(IP, 'Paris')

    assert_not @store.exist?(IP)
    assert_not @store.exist?("geocoder:#{Digest::SHA256.hexdigest(IP)}")
  end
end
