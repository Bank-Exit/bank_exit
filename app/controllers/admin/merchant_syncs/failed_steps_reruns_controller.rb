module Admin
  module MerchantSyncs
    class FailedStepsRerunsController < BaseController
      before_action :set_merchant_sync

      # @route POST /fr/admin/merchant_syncs/:merchant_sync_id/failed_steps_rerun {locale: "fr"} (admin_merchant_sync_failed_steps_rerun_fr)
      # @route POST /es/admin/merchant_syncs/:merchant_sync_id/failed_steps_rerun {locale: "es"} (admin_merchant_sync_failed_steps_rerun_es)
      # @route POST /de/admin/merchant_syncs/:merchant_sync_id/failed_steps_rerun {locale: "de"} (admin_merchant_sync_failed_steps_rerun_de)
      # @route POST /it/admin/merchant_syncs/:merchant_sync_id/failed_steps_rerun {locale: "it"} (admin_merchant_sync_failed_steps_rerun_it)
      # @route POST /en/admin/merchant_syncs/:merchant_sync_id/failed_steps_rerun {locale: "en"} (admin_merchant_sync_failed_steps_rerun_en)
      # @route POST /admin/merchant_syncs/:merchant_sync_id/failed_steps_rerun
      def create
        authorize! @merchant_sync, to: :rerun_failed_steps?

        merchant_sync_steps = @merchant_sync.rerunnable_steps

        # Shows the steps as running, and prevents to run them again meanwhile.
        merchant_sync_steps.each { it.update!(status: :pending) }
        ::MerchantSyncSteps::Rerun.call_later(*merchant_sync_steps)

        notice = t('.notice', count: merchant_sync_steps.size)

        # The steps are updated live: the page stays displayed.
        respond_to do |format|
          format.turbo_stream { flash.now[:notice] = notice }
          format.html { redirect_to admin_merchant_syncs_path, notice: notice }
        end
      end

      private

      def set_merchant_sync
        @merchant_sync = MerchantSync.find(params.expect(:merchant_sync_id))
      end
    end
  end
end
