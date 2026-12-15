module Admin
  module MerchantSyncSteps
    class RerunsController < BaseController
      before_action :set_merchant_sync_step

      # @route POST /fr/admin/merchant_sync_steps/:merchant_sync_step_id/rerun {locale: "fr"} (admin_merchant_sync_step_rerun_fr)
      # @route POST /es/admin/merchant_sync_steps/:merchant_sync_step_id/rerun {locale: "es"} (admin_merchant_sync_step_rerun_es)
      # @route POST /de/admin/merchant_sync_steps/:merchant_sync_step_id/rerun {locale: "de"} (admin_merchant_sync_step_rerun_de)
      # @route POST /it/admin/merchant_sync_steps/:merchant_sync_step_id/rerun {locale: "it"} (admin_merchant_sync_step_rerun_it)
      # @route POST /en/admin/merchant_sync_steps/:merchant_sync_step_id/rerun {locale: "en"} (admin_merchant_sync_step_rerun_en)
      # @route POST /admin/merchant_sync_steps/:merchant_sync_step_id/rerun
      def create
        authorize! @merchant_sync_step, to: :rerun?

        # Shows the step as running, and prevents to run it again meanwhile.
        @merchant_sync_step.update!(status: :pending)
        ::MerchantSyncSteps::Rerun.call_later(@merchant_sync_step)

        notice = t('.notice', step: @merchant_sync_step.message_for_step)

        # The steps are updated live: the page stays displayed.
        respond_to do |format|
          format.turbo_stream { flash.now[:notice] = notice }
          format.html { redirect_to admin_merchant_syncs_path, notice: notice }
        end
      end

      private

      def set_merchant_sync_step
        @merchant_sync_step = MerchantSyncStep.find(params.expect(:merchant_sync_step_id))
      end
    end
  end
end
