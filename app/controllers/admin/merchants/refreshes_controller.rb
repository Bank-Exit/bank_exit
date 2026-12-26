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
            if (alert = refresh_alert)
              flash.now[:alert] = alert
              render :create, status: :unprocessable_content
            else
              start_refresh
              flash.now[:notice] = t('.notice')
            end
          end
        end
      end

      private

      # @return [String, nil] why the merchants cannot be refreshed now
      def refresh_alert
        return t('.disabled') if Setting.current.merchants_sync_disabled?

        t('.alert', minutes: Setting.current.merchants_sync_delay) unless MerchantSync.refreshable?
      end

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
