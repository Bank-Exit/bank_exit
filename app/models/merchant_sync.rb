class MerchantSync < ApplicationRecord
  enum :mode, {
    sync: 0,
    clear: 1
  }

  enum :status, {
    pending: 0,
    success: 1,
    error: 2,
    success_with_error: 3
  }, default: :pending,
     validate: true

  enum :instigator, {
    task: 0,
    manual: 1
  }, default: :task

  has_one :nostr_event, as: :nostr_eventable, dependent: :destroy
  has_many :merchant_sync_steps, dependent: :destroy
  has_one_attached :raw_json

  accepts_nested_attributes_for :nostr_event

  validate :parse_json_strings, on: :update

  after_create_commit do
    MerchantSync.broadcast_to_admins do |stream|
      broadcast_admin_stats(stream)
      broadcast_prepend_to(stream, partial: 'admin/merchant_syncs/merchant_sync')
      broadcast_remove_to(stream, target: :merchant_syncs_empty)
    end
  end

  after_update_commit do
    if status_previously_changed?
      MerchantSync.broadcast_to_admins do |stream|
        broadcast_admin_stats(stream)
        broadcast_replace_to(stream, partial: 'admin/merchant_syncs/merchant_sync')

        # The steps row is a sibling of the replaced row: only shown while pending.
        target = ActionView::RecordIdentifier.dom_target(self, :steps_row)
        broadcast_remove_to(stream, target: target) unless pending?
      end
    end
  end

  SEARCHABLE_PAYLOADS = %i[
    payload_added_merchants
    payload_before_updated_merchants
    payload_updated_merchants
    payload_soft_deleted_merchants
  ].freeze

  # A sync pending for longer was interrupted, e.g. by a restart of the
  # server. Shorter than the 6 hours between two scheduled syncs, so that it
  # prevents one of them at most.
  MAX_DURATION = 5.hours

  # Yields the admin stream of each locale, within this locale, so that
  # the merchant syncs pages are updated live whatever their locale.
  #
  # @yieldparam stream [Array] admin merchant syncs stream of the locale
  def self.broadcast_to_admins
    I18n.available_locales.each do |locale|
      I18n.with_locale(locale) { yield [:admin, :merchant_syncs, locale] }
    end
  end

  # Searches the query in the JSON payloads, directly in SQL.
  def self.by_query(query)
    # Quoted as plain text: the JSON column type would otherwise encode it.
    pattern = Arel::Nodes.build_quoted("%#{sanitize_sql_like(query.to_s)}%")

    where(SEARCHABLE_PAYLOADS.map { arel_table[it].matches(pattern, '\\') }.reduce(:or))
  end

  # End of the last synchronization which updated the merchants, even when some
  # of its non critical steps failed.
  #
  # @return [ActiveSupport::TimeWithZone, nil]
  def self.merchants_updated_at
    sync.where(status: %i[success success_with_error]).order(id: :desc).pick(:ended_at)
  end

  # @return [Boolean] whether a manual synchronization is queued or running
  def self.manual_in_progress?
    sync.manual.pending.exists?(started_at: MAX_DURATION.ago..)
  end

  # Whether a new manual synchronization can be started, from the state
  # of the last one.
  #
  # @return [Boolean]
  def self.refreshable?
    last_sync = sync.last

    last_sync.nil? || last_sync.refreshable?
  end

  # Whether a new manual synchronization can follow this one: immediately
  # after a failure, otherwise once the `merchants_sync_delay`
  # of the {Setting} has elapsed since its end.
  #
  # @return [Boolean]
  def refreshable?
    return true if error?
    return false if pending?

    ended_at.before?(Setting.current.merchants_sync_delay.minutes.ago)
  end

  # @param attributes [Hash] other attributes saved at the end of the sync
  def mark_as_success!(**attributes)
    update!(
      status: :success,
      ended_at: Time.current,
      **attributes
    )
  end

  def mark_as_fail!
    update!(
      status: :error,
      ended_at: Time.current
    )
  end

  def with_details?
    !pending? && (
      added_merchants_count.positive? ||
      updated_merchants_count.positive? ||
      soft_deleted_merchants_count.positive?
    )
  end

  def purge_all_attachments_not_self
    MerchantSync.where.not(id: id)
                .includes(:raw_json_attachment)
                .where(active_storage_attachments: { name: 'raw_json' })
                .find_each do |record|
      record.raw_json.purge_later if record.raw_json.attached?
    end
  end

  def no_diff?
    payload_before_updated_merchants == payload_updated_merchants
  end

  # Merchants added by the sync and still available, found by the OSM
  # ids of its payload.
  #
  # @return [ActiveRecord::Relation<Merchant>]
  def added_merchants
    Merchant.available.where(original_identifier: payload_added_merchants.pluck('id'))
  end

  # OSM ids of the merchants fetched by the sync, read again from its
  # attached GeoJSON.
  #
  # @return [Array<String>]
  def geojson_merchant_ids
    geojson = JSON.parse(raw_json.download)

    geojson['features'].pluck('id')
  end

  # Failed steps which can run again, in the order of the sync, see
  # {MerchantSyncStep#rerunnable?}.
  #
  # @return [Array<MerchantSyncStep>]
  def rerunnable_steps
    merchant_sync_steps.error.order(:id).select(&:rerunnable?)
  end

  # Previous version of each updated merchant, matched by OSM id in
  # the order of `payload_updated_merchants`: the previous versions
  # are compacted, so their indexes can differ.
  #
  # Payloads edited by hand may not be lists of features: they are
  # then returned as they are.
  #
  # @return [Array<Hash, nil>, Object] nil when the previous version is unknown
  def previous_updated_merchants
    before = payload_before_updated_merchants
    after = payload_updated_merchants
    return before unless features?(before) && features?(after)

    before_by_id = before.index_by { it['id'] }

    after.map { before_by_id[it['id']] }
  end

  def nostr_event?
    merchant_sync_steps.publish_to_nostr.first&.success? &&
      nostr_event&.payload_event.present?
  end

  private

  def features?(payload)
    payload.is_a?(Array) && payload.all?(Hash)
  end

  def broadcast_admin_stats(stream)
    broadcast_replace_to(
      stream,
      target: 'merchant_stats',
      partial: 'admin/merchants/stats',
      locals: {
        merchant_sync: self,
        dashboard_presenter: Admin::DashboardPresenter.new
      }
    )
  end

  # Parses the JSON payloads edited by hand. The errors of the Nostr event
  # are added to the sync: its own errors are cleared by its validation.
  def parse_json_strings
    sync_fields = %i[
      payload_added_merchants
      payload_updated_merchants
      payload_soft_deleted_merchants
      payload_countries
    ]
    parse_json_fields(self, sync_fields)

    return if nostr_event.blank?

    parse_json_fields(nostr_event, %i[payload_event payload_response], error_prefix: 'nostr_event.')
  end

  # @param error_prefix [String] prefix of the error attributes, e.g.
  #   `nostr_event.` for `nostr_event.payload_event`
  def parse_json_fields(record, fields, error_prefix: '')
    fields.each do |field|
      value = record.public_send(field)
      next unless value.is_a?(String)

      begin
        record.public_send("#{field}=", JSON.parse(value))
      rescue JSON::ParserError
        errors.add(:"#{error_prefix}#{field}", 'is not a valid JSON')
      end
    end
  end
end

# == Schema Information
#
# Table name: merchant_syncs
# Database name: primary
#
#  id                               :integer          not null, primary key
#  started_at                       :datetime
#  ended_at                         :datetime
#  mode                             :integer          default("sync"), not null
#  status                           :integer          default("pending"), not null
#  instigator                       :integer          default("task"), not null
#  added_merchants_count            :integer          default(0), not null
#  updated_merchants_count          :integer          default(0), not null
#  soft_deleted_merchants_count     :integer          default(0), not null
#  payload_added_merchants          :json             not null
#  payload_before_updated_merchants :json             not null
#  payload_updated_merchants        :json             not null
#  payload_soft_deleted_merchants   :json             not null
#  payload_countries                :json             not null
#  created_at                       :datetime         not null
#  updated_at                       :datetime         not null
#  notes                            :text
#
