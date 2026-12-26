require 'test_helper'

class FetchMerchantsTest < ActiveSupport::TestCase
  MERCHANT_IDS = ['node/123', 'node/456', 'way/789'].freeze

  # Services called by the sync, replaced to record their calls.
  SIDE_SERVICES = [
    Merchants::CheckAndReportRemovedOnOSM,
    Merchants::AssignCountry,
    Merchants::AssignOpeningSlots,
    Merchants::AssignTimeZone,
    Merchants::CheckAndReactivate,
    NostrPublisher
  ].freeze

  # Non critical steps: the sync goes on when they fail.
  SIDE_STEPS = {
    Merchants::CheckAndReportRemovedOnOSM => :notify_github,
    Merchants::CheckAndReactivate => :reactivate_disabled,
    Merchants::AssignCountry => :assign_country,
    Merchants::AssignOpeningSlots => :assign_opening_slots,
    Merchants::AssignTimeZone => :assign_time_zone
  }.freeze

  FAILURE = ->(*) { raise StandardError, 'Failure' }

  setup do
    @calls = Hash.new { |calls, service| calls[service] = [] }
    @flashes = []

    stub_request(:get, /overpass-api.de/).with(query: hash_including(:data)).to_return_json(body: overpass_response)
  end

  # Disabled synchronization

  test 'should skip a scheduled sync when the synchronization is disabled' do
    Setting.current.update!(merchants_sync_enabled: false)

    assert_no_difference(-> { MerchantSync.count }) { sync }

    assert_not_requested :get, /overpass-api.de/
  end

  test 'should finish the manual sync started before the synchronization was disabled' do
    FactoryBot.create(:merchant_sync, :pending, instigator: :manual, started_at: 1.minute.ago, ended_at: nil)

    Setting.current.update!(merchants_sync_enabled: false)

    sync(instigator: :manual)

    assert_predicate MerchantSync.last, :success?
  end

  # Simultaneous syncs

  test 'should skip a scheduled sync during a manual one' do
    FactoryBot.create(:merchant_sync, :pending, instigator: :manual, started_at: 5.minutes.ago, ended_at: nil)

    assert_no_difference(-> { MerchantSync.count }) { sync }

    assert_not_requested :get, /overpass-api.de/
  end

  {
    'ended' => { status: :success, started_at: 5.minutes.ago },
    'was interrupted' => { status: :pending, started_at: 6.hours.ago, ended_at: nil }
  }.each do |description, attributes|
    test "should run a scheduled sync when the manual one #{description}" do
      FactoryBot.create(:merchant_sync, instigator: :manual, **attributes)

      assert_difference(-> { MerchantSync.task.success.count }, 1) { sync }
    end
  end

  test 'should run the manual sync created by the admin' do
    merchant_sync = FactoryBot.create(:merchant_sync, :pending, instigator: :manual,
                                                                started_at: 1.minute.ago, ended_at: nil)

    assert_no_difference(-> { MerchantSync.count }) { sync(instigator: :manual) }

    assert_predicate merchant_sync.reload, :success?
  end

  test 'should not take over an interrupted clearing' do
    clearing = FactoryBot.create(:merchant_sync, :pending, mode: :clear, ended_at: nil)

    assert_difference(-> { MerchantSync.sync.success.count }, 1) { sync }

    assert_predicate clearing.reload, :pending?
  end

  # Overpass API

  test 'should save the merchants of Overpass' do
    assert_difference(-> { Merchant.count }, 3) { sync }

    assert_statuses 'success', overpass_api: 'success'
  end

  test 'should retry Overpass when it is at capacity' do
    stub_request(:get, /overpass-api.de/).to_return(status: 502).then.to_return_json(body: overpass_response)

    sync

    assert_equal 3, Merchant.count
    assert_statuses 'success', overpass_api: 'success'
  end

  test 'should retry Overpass after a timeout' do
    stub_request(:get, /overpass-api.de/).to_raise(Net::ReadTimeout).then.to_return_json(body: overpass_response)

    sync

    assert_equal 3, Merchant.count
    assert_statuses 'success', overpass_api: 'success'
  end

  test 'should retry Overpass after an incomplete response' do
    incomplete_response = { elements: [], remark: 'runtime error: Query timed out' }
    stub_request(:get, /overpass-api.de/).to_return_json(body: incomplete_response)
                                         .then.to_return_json(body: overpass_response)

    sync

    assert_equal 3, Merchant.count
    assert_statuses 'success', overpass_api: 'success'
  end

  {
    'with a part of the merchants' => { elements: [{ type: 'node', id: 1 }], remark: 'runtime error: out of memory' },
    'without merchants' => { elements: [] }
  }.each do |description, response|
    test "should not disable the merchants when Overpass only answers #{description}" do
      stub_request(:get, /overpass-api.de/).to_return_json(body: response)

      sync

      assert_statuses 'error', overpass_api: 'error'
      assert_empty @calls[Merchants::CheckAndReportRemovedOnOSM]
    end
  end

  test 'should fail the sync when Overpass fails' do
    stub_request(:get, /overpass-api.de/).to_raise('Foobar error')

    assert_no_difference(-> { Merchant.count }) { sync }

    assert_statuses 'error', overpass_api: 'error'
    assert_equal [:alert], @flashes.uniq
  end

  test 'should show the failure with its error and backtrace to the admins only' do
    stub_request(:get, /overpass-api.de/).to_raise('Overpass <b>Exception</b>')

    sync

    alert = capture_turbo_stream_broadcasts(%i[admin flashes en]).sole.to_html

    assert_includes alert, I18n.t('merchants.refresh.refresh_failure', locale: :en)
    assert_includes alert, 'StandardError: Overpass &lt;b&gt;Exception&lt;/b&gt;'
    assert_includes alert, 'fetch_merchants.rb'
    assert_includes alert, '<details'
    assert_no_turbo_stream_broadcasts :flashes
  end

  test 'should announce the new merchants above the merchants of the map, otherwise as a flash' do
    sync

    targets = capture_turbo_stream_broadcasts(%i[flashes en]).map { [it['action'], it['targets']] }

    assert_equal [%w[update #added_merchants], ['prepend', 'body:not(:has(#added_merchants)) #flashes']], targets
  end

  test 'should announce the new merchants with a link to them on the map' do
    sync

    flash = capture_turbo_stream_broadcasts(%i[flashes en]).find { it['action'] == 'prepend' }
    link = Nokogiri::HTML5.fragment(flash.to_html).at_css('a[href="/en/map"]')

    assert_equal 'See 3 new merchants', link.text.squish
    assert_equal 3, link.css('.avatar').size
  end

  test 'should only let close the new merchants announced as a flash' do
    sync

    streams = capture_turbo_stream_broadcasts(%i[flashes en]).index_by { it['action'] }

    assert_includes streams['prepend'].to_html, 'data-removals-target="close"'
    assert_not_includes streams['update'].to_html, 'data-removals-target="close"'
  end

  test 'should not announce a sync without new merchants' do
    sync

    assert_empty capture_turbo_stream_broadcasts(%i[flashes en]) { sync }
  end

  test 'should store the features before and after the update of a merchant' do
    old_feature = { 'id' => 'node/123', 'properties' => { 'name' => 'Old name' } }
    FactoryBot.create(:merchant, identifier: '123', original_identifier: 'node/123',
                                 raw_feature: old_feature, created_at: 2.days.ago, updated_at: 2.days.ago)

    sync

    merchant_sync = MerchantSync.last

    assert_equal [old_feature], merchant_sync.payload_before_updated_merchants
    assert_equal ['node/123'], merchant_sync.payload_updated_merchants.pluck('id')
  end

  test 'should not list a merchant updated without change on OpenStreetMap' do
    feature = JSONToGeoJSON.call(JSON.parse(overpass_response))['features'].first
    FactoryBot.create(:merchant, identifier: '123', original_identifier: 'node/123',
                                 name: 'Old name', raw_feature: feature,
                                 created_at: 2.days.ago, updated_at: 2.days.ago)

    sync

    merchant_sync = MerchantSync.last

    assert_equal 0, merchant_sync.updated_merchants_count
    assert_predicate merchant_sync.payload_updated_merchants, :blank?
  end

  # Critical steps

  test 'should convert the Overpass response to GeoJSON once' do
    conversions = 0
    empty_geojson = lambda do |*|
      conversions += 1
      { features: [] }.as_json
    end

    sync(replacing: { [JSONToGeoJSON, :call] => empty_geojson })

    assert_equal 1, conversions
    assert_statuses 'success', convert_to_geojson: 'success'
  end

  {
    convert_to_geojson: [JSONToGeoJSON, :call],
    save_data: [Merchant, :upsert_all]
  }.each do |step, replaced_method|
    test "should fail the sync when the #{step} step fails" do
      sync(replacing: { replaced_method => FAILURE })

      assert_statuses 'error', step => 'error'
    end
  end

  test 'should attach the GeoJSON to the sync' do
    sync

    geojson = JSON.parse(MerchantSync.last.raw_json.download)

    assert_equal 'FeatureCollection', geojson['type']
    assert_statuses 'success', attach_json: 'success'
  end

  test 'should fail the sync when the GeoJSON cannot be attached' do
    # The service creates its own sync: make the attachment of this very sync fail.
    failing_attachment = lambda do |original, *args, **kwargs, &block|
      original.call(*args, **kwargs, &block).tap do |merchant_sync|
        merchant_sync.raw_json.define_singleton_method(:attach) { |*| raise StandardError }
      end
    end

    sync(replacing: { [MerchantSync, :find_or_create_by!] => failing_attachment })

    assert_not_predicate MerchantSync.last.raw_json, :attached?
    assert_statuses 'error', attach_json: 'error'
  end

  # Non critical steps

  test 'should report the merchants removed from OpenStreetMap' do
    sync

    assert_equal [[[MERCHANT_IDS], {}]], @calls[Merchants::CheckAndReportRemovedOnOSM]
  end

  SIDE_STEPS.each do |service, step|
    test "should run #{service} once" do
      sync

      assert_equal 1, @calls[service].size
      assert_statuses 'success', step => 'success'
    end

    test "should go on with the sync when #{service} fails" do
      sync(replacing: { [service, :call] => FAILURE })

      assert_statuses 'success_with_error', step => 'error'
    end
  end

  test 'should not assign the countries on demand' do
    sync(skip_countries: true)

    assert_empty @calls[Merchants::AssignCountry]
  end

  # Nostr

  test 'should publish the new merchants on Nostr when the feature is enabled' do
    sync(nostr: true)

    (merchant_sync, *), options = @calls[NostrPublisher].sole

    assert_instance_of MerchantSync, merchant_sync
    assert_instance_of String, options[:identifier]
    assert_statuses 'success', publish_to_nostr: 'success'
  end

  test 'should not publish on Nostr without new merchants' do
    stub_request(:get, /overpass-api.de/).with(query: hash_including(:data)).to_return_json(body: {})

    sync(nostr: true)

    assert_empty @calls[NostrPublisher]
  end

  test 'should not publish on Nostr when the feature is disabled' do
    sync(nostr: false)

    assert_empty @calls[NostrPublisher]
  end

  test 'should go on with the sync when the Nostr publication fails' do
    missing_key = ->(*) { raise NostrErrors::MissingPrivateKey }

    sync(nostr: true, replacing: { [NostrPublisher, :call] => missing_key })

    assert_statuses 'success_with_error', publish_to_nostr: 'error'
  end

  # Cache

  test 'should expire the cache of the merchants after a sync' do
    assert_equal 1, count_calls(Merchant, :expire_cache!) { sync }
  end

  test 'should expire the cache of the merchants after a failed sync' do
    stub_request(:get, /overpass-api.de/).to_raise('Foobar error')

    assert_equal 1, count_calls(Merchant, :expire_cache!) { sync }
  end

  private

  def overpass_response
    file_fixture('overpass_api_response.json').read
  end

  # Runs the sync with the side services recording their calls, without
  # waiting between the retries, and with the replaced methods.
  #
  # @param replacing [Hash{Array(Object, Symbol) => Proc}] implementations by object and method
  def sync(instigator: :task, skip_countries: false, nostr: false, replacing: {})
    stubs = SIDE_SERVICES.to_h { |service| [[service, :call], recorder(service)] }
    stubs[[Retry, :on]] = lambda do |original, *errors, **options, &block|
      original.call(*errors, **options, waiting_time: 0, &block)
    end
    stubs[[Merchant, :broadcast_flash]] = lambda do |original, type, *args, **kwargs|
      @flashes << type
      original.call(type, *args, **kwargs)
    end

    with_feature(:nostr, nostr) do
      with_stubs(stubs.merge(replacing)) { FetchMerchants.call(instigator, skip_countries: skip_countries) }
    end
  end

  def recorder(service)
    lambda do |_original, *args, **kwargs|
      @calls[service] << [args, kwargs]
      nil
    end
  end

  # Nests a `stub_method` for each stub.
  def with_stubs(stubs, &)
    return yield if stubs.empty?

    (object, method_name), implementation = stubs.first

    stub_method(object, method_name, implementation) { with_stubs(stubs.drop(1).to_h, &) }
  end

  def assert_statuses(sync_status, steps)
    merchant_sync = MerchantSync.last

    assert_equal sync_status, merchant_sync.status
    steps.each do |step, status|
      assert_equal status, merchant_sync.merchant_sync_steps.public_send(step).first.status, step
    end
  end
end
