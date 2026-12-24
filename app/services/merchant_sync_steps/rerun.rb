module MerchantSyncSteps
  # Runs again failed steps of a synchronization, see
  # {MerchantSyncStep#rerunnable?}. Enqueued from the admin, as some steps
  # are long, e.g. `assign_country` waits between two geocoder lookups.
  #
  # The steps run one after the other, in the order of the sync: e.g. the
  # time zones depend on the countries. A failing step does not stop the
  # next ones, as in the sync.
  #
  # @example
  #   merchant_sync_steps.each { it.update!(status: :pending) }
  #   MerchantSyncSteps::Rerun.call_later(*merchant_sync_steps)
  class Rerun < ApplicationService
    include Mixin::RerunnableSyncSteps

    attr_reader :merchant_sync_steps

    # @param merchant_sync_steps [Array<MerchantSyncStep>]
    def initialize(*merchant_sync_steps)
      @merchant_sync_steps = merchant_sync_steps.sort_by(&:id)
    end

    def call
      merchant_sync_steps.each { rerun(it) }
    end

    # The merchants may have changed, even when a step failed midway.
    def finish
      Merchant.expire_cache!
    end

    private

    def rerun(merchant_sync_step)
      merchant_sync = merchant_sync_step.merchant_sync

      perform_step(merchant_sync_step.step, merchant_sync) { geojson_merchant_ids(merchant_sync) }
      merchant_sync_step.mark_as_success!
    rescue StandardError => e
      merchant_sync_step.mark_as_fail(e)
    end

    # Downloaded once for both steps which need them.
    def geojson_merchant_ids(merchant_sync)
      @geojson_merchant_ids ||= {}
      @geojson_merchant_ids[merchant_sync.id] ||= merchant_sync.geojson_merchant_ids
    end
  end
end
