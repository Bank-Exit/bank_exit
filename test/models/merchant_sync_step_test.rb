require 'test_helper'

class MerchantSyncStepTest < ActiveSupport::TestCase
  include ActionCable::TestHelper

  I18n.available_locales.each do |locale|
    stream = "admin:merchant_syncs:#{locale}"

    test "should broadcast the created step to #{stream}" do
      merchant_sync = FactoryBot.create(:merchant_sync)

      assert_not_empty(capture_broadcasts(stream) do
        FactoryBot.create(:merchant_sync_step, merchant_sync: merchant_sync)
      end)
    end

    test "should broadcast the updated step to #{stream}" do
      step = FactoryBot.create(:merchant_sync_step, :pending)

      assert_not_empty capture_broadcasts(stream) { step.update!(status: :success) }
    end
  end

  test 'should mark the failed sync as successful when its last failed step succeeds' do
    country_step = country_step_of_failed_sync(status: :error)

    country_step.update(status: :success)

    assert_predicate country_step.merchant_sync.reload, :success?
  end

  test 'should keep the sync failed when one of its steps fails' do
    country_step = country_step_of_failed_sync(status: :pending)

    country_step.update(status: :error)

    assert_predicate country_step.merchant_sync.reload, :error?
  end

  test 'should mark the failed sync as successful when its last failed step succeeds once run again' do
    country_step = country_step_of_failed_sync(status: :error)
    country_step.update!(status: :pending)
    country_step.update!(status: :success)

    assert_predicate country_step.merchant_sync.reload, :success?
  end

  test 'should keep a running sync pending when all its steps succeed' do
    merchant_sync = FactoryBot.create(:merchant_sync, :pending)
    step = FactoryBot.create(:merchant_sync_step, :assign_country, :pending, merchant_sync: merchant_sync)

    step.update!(status: :success)

    assert_predicate merchant_sync.reload, :pending?
  end

  test 'should run again a failed non critical step of the last sync' do
    step = FactoryBot.create(:merchant_sync_step, :assign_time_zone, :error, merchant_sync: last_sync)

    assert_predicate step, :rerunnable?
  end

  %i[notify_github reactivate_disabled].each do |step_name|
    test "should run again the #{step_name} step of the last sync from its GeoJSON" do
      last_sync.raw_json.attach(io: StringIO.new('{"features":[]}'), filename: 'merchants.json')
      step = FactoryBot.create(:merchant_sync_step, step_name, :error, merchant_sync: last_sync)

      assert_predicate step, :rerunnable?
    end

    test "should not run again the #{step_name} step of a sync without GeoJSON" do
      step = FactoryBot.create(:merchant_sync_step, step_name, :error, merchant_sync: last_sync)

      assert_not_predicate step, :rerunnable?
    end
  end

  test 'should not run again a step which did not fail' do
    step = FactoryBot.create(:merchant_sync_step, :assign_time_zone, :success, merchant_sync: last_sync)

    assert_not_predicate step, :rerunnable?
  end

  %i[save_data diff_change].each do |step_name|
    test "should not run again the #{step_name} step" do
      step = FactoryBot.create(:merchant_sync_step, step_name, :error, merchant_sync: last_sync)

      assert_not_predicate step, :rerunnable?
    end
  end

  test 'should not run again a step of an older sync' do
    step = FactoryBot.create(:merchant_sync_step, :assign_time_zone, :error, merchant_sync: last_sync)
    FactoryBot.create(:merchant_sync, :success, mode: :sync)

    assert_not_predicate step, :rerunnable?
  end

  test 'should run again the failed Nostr publication of an older sync' do
    step = FactoryBot.create(:merchant_sync_step, :publish_to_nostr, :error, merchant_sync: last_sync)
    FactoryBot.create(:merchant_sync, :success, mode: :sync)

    with_feature(:nostr, true) { assert_predicate step, :rerunnable? }
  end

  test 'should not run again the failed Nostr publication when Nostr is disabled' do
    step = FactoryBot.create(:merchant_sync_step, :publish_to_nostr, :error, merchant_sync: last_sync)

    with_feature(:nostr, false) { assert_not_predicate step, :rerunnable? }
  end

  test 'should not run again a step while its sync is running' do
    merchant_sync = FactoryBot.create(:merchant_sync, :pending, mode: :sync)
    step = FactoryBot.create(:merchant_sync_step, :assign_time_zone, :error, merchant_sync: merchant_sync)

    assert_not_predicate step, :rerunnable?
  end

  private

  def last_sync
    @last_sync ||= FactoryBot.create(:merchant_sync, :success_with_error, mode: :sync)
  end

  # @return [MerchantSyncStep] the country assignment step of a failed sync,
  #   whose other steps succeeded
  def country_step_of_failed_sync(status:)
    merchant_sync = FactoryBot.create(:merchant_sync, :error)
    %i[init overpass_api save_data].each do |step|
      FactoryBot.create(:merchant_sync_step, step, :success, merchant_sync: merchant_sync)
    end

    FactoryBot.create(:merchant_sync_step, :assign_country, status, merchant_sync: merchant_sync)
  end
end
