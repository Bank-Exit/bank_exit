module Mixin
  # Work of the steps shared by {FetchMerchants} and
  # {MerchantSyncSteps::Rerun}, see {MerchantSyncStep#rerunnable?}. Each
  # service tracks the status of the steps in its own way.
  module RerunnableSyncSteps
    private

    # The issue and the note are written in the default locale, whatever the
    # one of the admin who starts the sync.
    #
    # @param step [Symbol, String] a {MerchantSyncStep} step
    # @param merchant_sync [MerchantSync]
    # @yieldreturn [Array<String>] OSM ids of the merchants fetched by the
    #   sync, only read by the steps which need them
    # @raise [ArgumentError] when the step can not run again
    def perform_step(step, merchant_sync)
      case step.to_sym
      when :notify_github
        I18n.with_locale(I18n.default_locale) { Merchants::CheckAndReportRemovedOnOSM.call(yield) }
      when :reactivate_disabled then Merchants::CheckAndReactivate.call(yield)
      when :assign_country then Merchants::AssignCountry.call
      when :assign_opening_slots then Merchants::AssignOpeningSlots.call
      when :assign_time_zone then Merchants::AssignTimeZone.call
      when :purge_old_attachments then merchant_sync.purge_all_attachments_not_self
      when :publish_to_nostr
        I18n.with_locale(I18n.default_locale) do
          NostrPublisher.call(merchant_sync, identifier: SecureRandom.uuid)
        end
      else raise ArgumentError, "The #{step} step can not run again"
      end
    end
  end
end
