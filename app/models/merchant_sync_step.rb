require 'retry'

class MerchantSyncStep < ApplicationRecord
  enum :step, {
    init: 0,
    overpass_api: 1,
    convert_to_geojson: 2,
    save_data: 3,
    attach_json: 4,
    notify_github: 5,
    reactivate_disabled: 6,
    assign_country: 7,
    diff_change: 8,
    purge_old_attachments: 9,
    publish_to_nostr: 10,
    end_of_sync: 11,

    init_clear: 12,
    fetch_outdated: 13,
    clear_outdated: 14,
    end_of_clear: 15,

    assign_opening_slots: 16,
    assign_time_zone: 17
  }, default: :init,
     validate: true

  enum :status, {
    pending: 0,
    success: 1,
    error: 2
  }, default: :pending,
     validate: true

  belongs_to :merchant_sync

  after_create_commit do
    MerchantSync.broadcast_to_admins do |stream|
      target = ActionView::RecordIdentifier.dom_target(merchant_sync, :steps)
      broadcast_append_to(stream, target: target)
    end
  end

  after_update_commit do
    MerchantSync.broadcast_to_admins { |stream| broadcast_replace_to(stream) }

    recovered = status_previously_changed?(from: :error, to: :success)

    merchant_sync.mark_as_success! if recovered && merchant_sync.merchant_sync_steps.all?(&:success?)
  end

  def mark_as_success!
    update!(
      status: :success,
      payload_error: {}
    )
  end

  def mark_as_fail(exception)
    update(
      status: :error,
      payload_error: {
        exception: exception.class.name,
        message: exception.message,
        backtrace: exception.backtrace
      }
    )
  end

  def message_for_step
    I18n.t(step, scope: 'merchant_sync_steps')
  end

  def retried?
    retries_count.positive?
  end

  # Whether the step is waiting for, or running, a new attempt.
  def retrying?
    pending? && retried?
  end

  # Deduced from the default backoff of {Retry}, counted from the last
  # failed attempt, when `retries_count` was saved. Its ±10 % jitter
  # is unknown: the actual attempt can start a few seconds apart.
  #
  # @return [ActiveSupport::TimeWithZone]
  def next_retry_at
    updated_at + Retry.backoff(retries_count)
  end

  # @return [Integer] seconds before the next attempt, 0 once started
  def seconds_before_retry
    [(next_retry_at - Time.current).ceil, 0].max
  end
end

# == Schema Information
#
# Table name: merchant_sync_steps
# Database name: primary
#
#  id               :integer          not null, primary key
#  step             :integer          default("init"), not null
#  status           :integer          default("pending"), not null
#  payload_error    :json             not null
#  merchant_sync_id :integer          not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  retries_count    :integer          default(0), not null
#
# Indexes
#
#  index_merchant_sync_steps_on_merchant_sync_id  (merchant_sync_id)
#
# Foreign Keys
#
#  merchant_sync_id  (merchant_sync_id => merchant_syncs.id)
#
