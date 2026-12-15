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

    # A failed step, set as running by the admin.
    def rerun_step(step)
      FactoryBot.create(:merchant_sync_step, step, :pending, merchant_sync: @merchant_sync)
    end
  end
end
