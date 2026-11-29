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

  before_update :parse_json_strings

  after_create_commit do
    I18n.available_locales.each do |locale|
      I18n.with_locale(locale) do
        broadcast_admin_stats
        broadcast_admin_prepend_table_row
        broadcast_admin_remove_empty_table_row
      end
    end
  end

  after_update_commit do
    if status_previously_changed?
      I18n.available_locales.each do |locale|
        I18n.with_locale(locale) do
          broadcast_admin_stats
          broadcast_admin_replace_table_row
        end
      end
    end
  end

  SEARCHABLE_PAYLOADS = %i[
    payload_added_merchants
    payload_before_updated_merchants
    payload_updated_merchants
    payload_soft_deleted_merchants
  ].freeze

  # Searches the query in the JSON payloads, directly in SQL.
  def self.by_query(query)
    # Quoted as plain text: the JSON column type would otherwise encode it.
    pattern = Arel::Nodes.build_quoted("%#{sanitize_sql_like(query.to_s)}%")

    where(SEARCHABLE_PAYLOADS.map { arel_table[it].matches(pattern, '\\') }.reduce(:or))
  end

  def mark_as_success!
    update!(
      status: :success,
      ended_at: Time.current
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

  def nostr_event?
    merchant_sync_steps.publish_to_nostr.first&.success? &&
      nostr_event&.payload_event.present?
  end

  private

  def broadcast_admin_stats
    broadcast_replace_to(
      stream_name,
      target: 'merchant_stats',
      partial: 'admin/merchants/stats',
      locals: {
        merchant_sync: self,
        dashboard_presenter: Admin::DashboardPresenter.new
      }
    )
  end

  def broadcast_admin_prepend_table_row
    broadcast_prepend_to(
      stream_name,
      partial: 'admin/merchant_syncs/merchant_sync'
    )
  end

  def broadcast_admin_replace_table_row
    broadcast_replace_to(
      stream_name,
      partial: 'admin/merchant_syncs/merchant_sync'
    )
  end

  def broadcast_admin_remove_empty_table_row
    broadcast_remove_to(
      stream_name,
      target: :merchant_syncs_empty
    )
  end

  def stream_name
    [:admin, :merchant_syncs, I18n.locale]
  end

  def parse_json_strings
    %i[
      payload_added_merchants
      payload_updated_merchants
      payload_soft_deleted_merchants
      payload_countries
    ].each do |field|
      value = public_send(field)
      next unless value.is_a?(String)

      begin
        public_send("#{field}=", JSON.parse(value))
      rescue JSON::ParserError
        errors.add(field, 'is not a valid JSON')
      end
    end

    return if nostr_event.blank?

    %i[
      payload_event
      payload_response
    ].each do |field|
      value = nostr_event.public_send(field)
      next unless value.is_a?(String)

      begin
        nostr_event.public_send("#{field}=", JSON.parse(value))
      rescue JSON::ParserError
        nostr_event.errors.add(field, 'is not a valid JSON')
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
#  status                           :integer          default(0), not null
#  instigator                       :integer          default(0), not null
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
