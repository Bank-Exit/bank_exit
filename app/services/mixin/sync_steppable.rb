module Mixin
  # Tracks each step of a service working on a {MerchantSync},
  # stored in `@merchant_sync`, as a {MerchantSyncStep}.
  #
  # @example
  #   class MySync < ApplicationService
  #     include Mixin::SyncSteppable
  #
  #     def call
  #       data = run_step(:overpass_api, critical: true) { fetch_data }
  #       run_step(:notify_github) { notify(data) }
  #     end
  #   end
  module SyncSteppable
    private

    # Runs the block as a sync step, marked as success or error.
    #
    # @param step [Symbol] a {MerchantSyncStep} step
    # @param critical [Boolean] re-raise the error to stop the sync
    # @yieldparam merchant_sync_step [MerchantSyncStep] the running step
    # @return [Object, nil] the block result, nil when a non critical step fails
    def run_step(step, critical: false)
      merchant_sync_step = @merchant_sync.merchant_sync_steps.create!(step: step)

      begin
        result = yield(merchant_sync_step)
        merchant_sync_step.success!
        result
      rescue StandardError => e
        merchant_sync_step.mark_as_fail(e)
        raise if critical
      end
    end
  end
end
