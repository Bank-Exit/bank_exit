require 'retry'

# This service is responsible to fetch merchants map data from
# the Overpass API.
class FetchMerchants < ApplicationService
  include Mixin::SyncSteppable

  RETRYABLE_ERRORS = [HTTParty::Error, Timeout::Error].freeze

  attr_reader :instigator, :skip_countries

  def initialize(instigator = :task, skip_countries: false)
    @instigator = instigator
    @skip_countries = skip_countries

    # Snapshot taken before the sync, indexed by OSM id.
    @current_features = Merchant.pluck(:original_identifier, :raw_feature).to_h
  end

  def prepare
    @merchant_sync = MerchantSync.find_or_create_by!(
      status: :pending,
      instigator: instigator
    ) do |merchant_sync|
      merchant_sync.started_at = Time.current
    end

    @merchant_sync.merchant_sync_steps.create!(status: :success)
  end

  def call
    overpass_response = overpass_api_step
    geojson, geojson_merchant_ids = convert_to_geojson_step(overpass_response)

    save_data_step(geojson)
    assign_opening_slots_step
    assign_country_step unless skip_countries?
    # The time zone depends on the country.
    assign_time_zone_step

    notify_github_step(geojson_merchant_ids)
    reactivate_disabled_step(geojson_merchant_ids)
    diff_change_step

    attach_json_step(geojson)
    purge_old_attachments_step

    if FeatureFlag.enabled?(:nostr) &&
       @merchant_sync.added_merchants_count.positive?
      publish_to_nostr_step
    end

    @merchant_sync.merchant_sync_steps.create!(step: :end_of_sync, status: :success)

    status = @merchant_sync.merchant_sync_steps.any?(&:error?) ? :success_with_error : :success
    @merchant_sync.update!(
      status: status,
      ended_at: Time.current
    )
  rescue StandardError => e
    @merchant_sync.mark_as_fail!

    Merchant.broadcast_admin_error('merchants.refresh.refresh_failure', e)
  end

  # The cache is always expired, as data may have been saved
  # before a failing step.
  def finish
    Merchant.expire_cache!
    broadcast_success unless @merchant_sync.error?
  end

  private

  # Broadcast with message scoped by locale
  def broadcast_success
    return unless @merchant_sync.added_merchants_count.positive?

    I18n.available_locales.each do |locale|
      I18n.with_locale(locale) { broadcast_added_merchants(locale) }
    end
  end

  # Shows the icons of a few new merchants in a link to all of them, as the
  # new posts of a social network: above the merchants of the map, otherwise
  # as a flash. The selectors choose the destination in the page itself.
  def broadcast_added_merchants(locale)
    stream = [:flashes, locale]
    locals = {
      merchants: @merchant_sync.added_merchants.limit(3).to_a,
      count: @merchant_sync.added_merchants_count
    }

    Turbo::StreamsChannel.broadcast_update_to(
      stream,
      targets: '#added_merchants',
      partial: 'merchants/added_flash',
      locals: locals.merge(closable: false)
    )

    Turbo::StreamsChannel.broadcast_prepend_to(
      stream,
      targets: 'body:not(:has(#added_merchants)) #flashes',
      partial: 'merchants/added_flash',
      locals: locals
    )
  end

  # Critical steps: the sync stops when they fail.

  def overpass_api_step
    run_step(:overpass_api, critical: true) do |merchant_sync_step|
      on_retry = ->(retries) { merchant_sync_step.update!(retries_count: retries) }

      Retry.on(*RETRYABLE_ERRORS, on_retry: on_retry) { OverpassAPI.new.fetch_merchants }
    end
  end

  def convert_to_geojson_step(response)
    run_step(:convert_to_geojson, critical: true) do
      geojson = JSONToGeoJSON.call(response.parsed_response)

      [geojson, geojson['features'].pluck('id')]
    end
  end

  def save_data_step(geojson)
    run_step(:save_data, critical: true) { upsert_merchants_to_database(geojson) }
  end

  def attach_json_step(geojson)
    run_step(:attach_json, critical: true) do
      @merchant_sync.raw_json.attach(
        io: StringIO.new(geojson.to_json),
        filename: "overpass_merchants_#{Time.current.to_fs(:number)}.json",
        content_type: 'application/json'
      )
    end
  end

  # Non critical steps: the sync goes on when they fail.

  def notify_github_step(geojson_merchant_ids)
    run_step(:notify_github) do
      I18n.with_locale(I18n.default_locale) do
        Merchants::CheckAndReportRemovedOnOSM.call(geojson_merchant_ids)
      end
    end
  end

  def reactivate_disabled_step(geojson_merchant_ids)
    run_step(:reactivate_disabled) { Merchants::CheckAndReactivate.call(geojson_merchant_ids) }
  end

  def assign_country_step
    run_step(:assign_country) { Merchants::AssignCountry.call }
  end

  def assign_opening_slots_step
    run_step(:assign_opening_slots) { Merchants::AssignOpeningSlots.call }
  end

  def assign_time_zone_step
    run_step(:assign_time_zone) { Merchants::AssignTimeZone.call }
  end

  def diff_change_step
    run_step(:diff_change) do
      ended_at = Time.current

      added_merchants = Merchant.where(created_at: @merchant_sync.started_at..ended_at)
      soft_deleted_merchants = Merchant.where(deleted_at: @merchant_sync.started_at..ended_at)
      updated_merchants = Merchant.where(updated_at: @merchant_sync.started_at..ended_at)
                                  .where.not(id: added_merchants)
                                  .where.not(id: soft_deleted_merchants)

      # Only load the needed columns, once per relation.
      added_features = added_merchants.pluck(:raw_feature)
      soft_deleted_features = soft_deleted_merchants.pluck(:raw_feature)
      # A merchant is updated by the sync itself (country, computed
      # columns): only keep the ones whose OSM feature changed.
      updated_rows = updated_merchants.pluck(:original_identifier, :raw_feature)
                                      .reject { |id, feature| @current_features[id] == feature }

      if updated_rows.any?
        updated_identifiers = updated_rows.map(&:first)

        @merchant_sync.payload_before_updated_merchants = @current_features.values_at(*updated_identifiers).compact
        @merchant_sync.payload_updated_merchants = updated_rows.map(&:last)
      end

      @merchant_sync.update!(
        added_merchants_count: added_features.size,
        updated_merchants_count: updated_rows.size,
        soft_deleted_merchants_count: soft_deleted_features.size,

        payload_added_merchants: added_features,
        payload_soft_deleted_merchants: soft_deleted_features
      )
    end
  end

  def purge_old_attachments_step
    run_step(:purge_old_attachments) { @merchant_sync.purge_all_attachments_not_self }
  end

  def publish_to_nostr_step
    run_step(:publish_to_nostr) do
      I18n.with_locale(I18n.default_locale) do
        NostrPublisher.call(@merchant_sync, identifier: SecureRandom.uuid)
      end
    end
  end

  # Store data into database within a batch insert
  def upsert_merchants_to_database(geojson)
    rows = geojson['features']
    data = rows.map do |feature|
      Merchants::FeatureMapper.new(feature).to_h
    end.compact_blank

    Merchant.upsert_all(data, unique_by: :identifier)
  end

  def skip_countries?
    skip_countries
  end
end
