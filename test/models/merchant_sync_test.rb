require 'test_helper'

class MerchantSyncTest < ActiveSupport::TestCase
  include ActionCable::TestHelper
  include ActiveJob::TestHelper

  I18n.available_locales.each do |locale|
    stream = "admin:merchant_syncs:#{locale}"

    test "should broadcast the stats, the new row and the empty row removal on creation to #{stream}" do
      assert_broadcasts(stream, 3) { FactoryBot.create(:merchant_sync) }
    end

    test "should broadcast the stats, the row and the steps row removal on a status change to #{stream}" do
      merchant_sync = FactoryBot.create(:merchant_sync)

      assert_broadcasts(stream, 3) { merchant_sync.update!(status: :success) }
    end

    test "should not broadcast the other changes to #{stream}" do
      merchant_sync = FactoryBot.create(:merchant_sync)

      assert_no_broadcasts(stream) { merchant_sync.update!(notes: 'Notes') }
    end
  end

  test 'should search the syncs by merchant name, whatever the case' do
    added = FactoryBot.create(:merchant_sync, payload_added_merchants: [{ name: 'Boulangerie Dupont' }])
    FactoryBot.create(:merchant_sync, payload_countries: { name: 'Boulangerie' })

    assert_equal [added], MerchantSync.by_query('boulangerie')
  end

  test 'should search the syncs by OSM id' do
    updated = FactoryBot.create(:merchant_sync, payload_updated_merchants: [{ id: 'node/1234' }])
    FactoryBot.create(:merchant_sync, payload_added_merchants: [{ name: 'Boulangerie Dupont' }])

    assert_equal [updated], MerchantSync.by_query('node/1234')
  end

  test 'should not treat the LIKE wildcards of the query as wildcards' do
    FactoryBot.create(:merchant_sync, payload_added_merchants: [{ name: 'Boulangerie Dupont' }])

    assert_empty MerchantSync.by_query('%')
  end

  test 'should not have any merchants update without a synchronization' do
    assert_nil MerchantSync.merchants_updated_at
  end

  %i[success success_with_error].each do |status|
    test "should update the merchants with a synchronization in #{status}" do
      FactoryBot.create(:merchant_sync, :success, ended_at: 3.days.ago)
      merchant_sync = FactoryBot.create(:merchant_sync, status, ended_at: 2.days.ago)

      assert_equal merchant_sync.reload.ended_at, MerchantSync.merchants_updated_at
    end
  end

  {
    'a cleanup' => { mode: :clear, status: :success },
    'a failed synchronization' => { status: :error },
    'a running synchronization' => { status: :pending, ended_at: nil }
  }.each do |description, attributes|
    test "should not update the merchants with #{description}" do
      merchant_sync = FactoryBot.create(:merchant_sync, :success, ended_at: 2.days.ago)
      FactoryBot.create(:merchant_sync, **attributes)

      assert_equal merchant_sync.reload.ended_at, MerchantSync.merchants_updated_at
    end
  end

  test 'should match the previous updated merchants by id' do
    merchant_sync = MerchantSync.new(
      payload_before_updated_merchants: [{ 'id' => 'node/2', 'v' => 1 }],
      payload_updated_merchants: [{ 'id' => 'node/1', 'v' => 2 }, { 'id' => 'node/2', 'v' => 2 }]
    )

    assert_equal [nil, { 'id' => 'node/2', 'v' => 1 }], merchant_sync.previous_updated_merchants
  end

  test 'should keep the previous payload when it is not a list of features' do
    merchant_sync = MerchantSync.new(
      payload_before_updated_merchants: { 'foo' => 'bar' },
      payload_updated_merchants: { 'foo' => 'bar2' }
    )

    assert_equal({ 'foo' => 'bar' }, merchant_sync.previous_updated_merchants)
  end

  test 'should purge the JSON of the other syncs only' do
    merchant_sync, other_sync = FactoryBot.create_list(:merchant_sync, 2).each do |sync|
      sync.raw_json.attach(io: StringIO.new('{}'), filename: 'sync.json', content_type: 'application/json')
    end

    assert_enqueued_with(job: ActiveStorage::PurgeJob, args: [other_sync.raw_json.blob]) do
      merchant_sync.purge_all_attachments_not_self
    end
    assert_enqueued_jobs 1, only: ActiveStorage::PurgeJob
  end
end
