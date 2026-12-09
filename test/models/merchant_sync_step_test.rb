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

  private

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
