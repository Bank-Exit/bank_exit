require 'test_helper'

module MerchantSyncSteps
  class RerunTest < ActiveSupport::TestCase
    setup do
      @merchant_sync = FactoryBot.create(:merchant_sync, :success_with_error, mode: :sync)
      FactoryBot.create(:merchant_sync_step, :save_data, :success, merchant_sync: @merchant_sync)
    end

    test 'should run the service of the step again' do
      merchant = FactoryBot.create(:merchant, country: 'ES', latitude: 28.12, longitude: -15.43)
      merchant.update_columns(time_zone: nil)

      Rerun.call(rerun_step(:assign_time_zone))

      assert_equal 'Atlantic/Canary', merchant.reload.time_zone
    end

    test 'should mark the step and its sync as successful' do
      step = rerun_step(:assign_time_zone)

      Rerun.call(step)

      assert_predicate step.reload, :success?
      assert_predicate @merchant_sync.reload, :success?
    end

    test 'should mark the step as failed again when its service fails' do
      step = rerun_step(:assign_opening_slots)

      stub_method(::Merchants::AssignOpeningSlots, :call, ->(*) { raise StandardError, 'Failure' }) do
        Rerun.call(step)
      end

      assert_predicate step.reload, :error?
      assert_equal 'Failure', step.payload_error['message']
      assert_predicate @merchant_sync.reload, :success_with_error?
    end

    test 'should publish the sync on Nostr again' do
      calls = []

      stub_method(NostrPublisher, :call, ->(_original, *args, **kwargs) { calls << [args, kwargs] }) do
        Rerun.call(rerun_step(:publish_to_nostr))
      end

      (merchant_sync, *), options = calls.sole

      assert_equal @merchant_sync, merchant_sync
      assert_instance_of String, options[:identifier]
    end

    test 'should reactivate the merchants fetched again by the sync' do
      merchant = FactoryBot.create(:merchant, deleted_at: 1.day.ago)
      attach_geojson(merchant)

      Rerun.call(rerun_step(:reactivate_disabled))

      assert_not_predicate merchant.reload, :deleted?
    end

    test 'should soft delete the merchants not fetched by the sync' do
      fetched_merchant = FactoryBot.create(:merchant)
      removed_merchant = FactoryBot.create(:merchant)
      attach_geojson(fetched_merchant)

      with_feature(:github, false) { Rerun.call(rerun_step(:notify_github)) }

      assert_not_predicate fetched_merchant.reload, :deleted?
      assert_predicate removed_merchant.reload, :deleted?
    end

    test 'should read the GeoJSON of the sync once for both its steps' do
      attach_geojson(FactoryBot.create(:merchant))
      steps = [rerun_step(:notify_github), rerun_step(:reactivate_disabled)]

      reads = count_calls(@merchant_sync, :geojson_merchant_ids) do
        with_feature(:github, false) { Rerun.call(*steps) }
      end

      assert_equal 1, reads
    end

    test 'should purge the GeoJSON of the other syncs again' do
      step = rerun_step(:purge_old_attachments)

      assert_equal 1, count_calls(@merchant_sync, :purge_all_attachments_not_self) { Rerun.call(step) }
      assert_predicate step.reload, :success?
    end

    test 'should run the next steps when one of them fails again' do
      opening_slots_step = rerun_step(:assign_opening_slots)
      time_zone_step = rerun_step(:assign_time_zone)

      stub_method(::Merchants::AssignOpeningSlots, :call, ->(*) { raise StandardError, 'Failure' }) do
        Rerun.call(time_zone_step, opening_slots_step)
      end

      assert_predicate opening_slots_step.reload, :error?
      assert_predicate time_zone_step.reload, :success?
    end

    test 'should run the steps in the order of the sync' do
      country_step = rerun_step(:assign_country)
      time_zone_step = rerun_step(:assign_time_zone)
      services = []
      record = ->(service) { ->(*) { services << service } }

      stub_method(::Merchants::AssignCountry, :call, record.call(:country)) do
        stub_method(::Merchants::AssignTimeZone, :call, record.call(:time_zone)) do
          Rerun.call(time_zone_step, country_step)
        end
      end

      assert_equal %i[country time_zone], services
    end

    test 'should not run a step which can not run again' do
      step = rerun_step(:diff_change)

      Rerun.call(step)

      assert_predicate step.reload, :error?
      assert_equal 'ArgumentError', step.payload_error['exception']
    end

    private

    # GeoJSON attached at the end of the sync, as by {FetchMerchants}.
    def attach_geojson(*merchants)
      features = merchants.map { { type: 'Feature', id: it.original_identifier } }

      @merchant_sync.raw_json.attach(
        io: StringIO.new({ type: 'FeatureCollection', features: features }.to_json),
        filename: 'overpass_merchants.json',
        content_type: 'application/json'
      )
    end

    # A failed step, set as running by the admin.
    def rerun_step(step)
      FactoryBot.create(:merchant_sync_step, step, :pending, merchant_sync: @merchant_sync)
    end
  end
end
