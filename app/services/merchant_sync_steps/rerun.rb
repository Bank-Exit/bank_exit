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
      run_step(merchant_sync_step)
      merchant_sync_step.mark_as_success!
    rescue StandardError => e
      merchant_sync_step.mark_as_fail(e)
    end

    def run_step(merchant_sync_step)
      case merchant_sync_step.step
      when 'notify_github' then notify_github(merchant_sync_step.merchant_sync)
      when 'reactivate_disabled'
        Merchants::CheckAndReactivate.call(geojson_merchant_ids(merchant_sync_step.merchant_sync))
      when 'assign_country' then Merchants::AssignCountry.call
      when 'assign_opening_slots' then Merchants::AssignOpeningSlots.call
      when 'assign_time_zone' then Merchants::AssignTimeZone.call
      when 'purge_old_attachments' then merchant_sync_step.merchant_sync.purge_all_attachments_not_self
      when 'publish_to_nostr' then publish_to_nostr(merchant_sync_step.merchant_sync)
      else raise ArgumentError, "The #{merchant_sync_step.step} step can not run again"
      end
    end

    # Like {FetchMerchants}: the issue is written in the default locale.
    def notify_github(merchant_sync)
      I18n.with_locale(I18n.default_locale) do
        Merchants::CheckAndReportRemovedOnOSM.call(geojson_merchant_ids(merchant_sync))
      end
    end

    # Downloaded once for both steps which need them.
    def geojson_merchant_ids(merchant_sync)
      @geojson_merchant_ids ||= {}
      @geojson_merchant_ids[merchant_sync.id] ||= merchant_sync.geojson_merchant_ids
    end

    # Like {FetchMerchants}: the note is written in the default locale.
    def publish_to_nostr(merchant_sync)
      I18n.with_locale(I18n.default_locale) do
        NostrPublisher.call(merchant_sync, identifier: SecureRandom.uuid)
      end
    end
  end
end
