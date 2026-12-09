module Admin
  module Merchants
    class RefreshesController < BaseController
      # @route POST /fr/admin/merchants/refresh {locale: "fr"} (admin_merchants_refresh_fr)
      # @route POST /es/admin/merchants/refresh {locale: "es"} (admin_merchants_refresh_es)
      # @route POST /de/admin/merchants/refresh {locale: "de"} (admin_merchants_refresh_de)
      # @route POST /it/admin/merchants/refresh {locale: "it"} (admin_merchants_refresh_it)
      # @route POST /en/admin/merchants/refresh {locale: "en"} (admin_merchants_refresh_en)
      # @route POST /admin/merchants/refresh
      def create
        authorize! with: Admin::Merchants::RefreshesPolicy

        respond_to do |format|
          format.turbo_stream do
            if MerchantSync.refreshable?
              start_refresh
              flash.now[:notice] = t('.notice')
            else
              flash.now[:alert] = t('.alert', minutes: Setting::MERCHANTS_DELTA_SYNC_TIME.in_minutes.to_i)
              render :create, status: :unprocessable_content
            end
          end
        end
      end

      private

      def start_refresh
        MerchantSync.create!(
          instigator: :manual,
          status: :pending,
          started_at: Time.current
        )
        FetchMerchants.call_later(:manual)
      end
    end
  end
end
