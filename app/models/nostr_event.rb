# Publication of the new merchants on Nostr. There is one per day since they
# are published by {NostrPublisher} at the end of the day, whereas the oldest
# ones were published after each synchronization.
class NostrEvent < ApplicationRecord
  enum :status, {
    pending: 0,
    success: 1,
    error: 2
  }, default: :pending,
     validate: true

  validates :published_on, presence: true
  validates :identifier, presence: true, uniqueness: true

  def mark_as_fail!(exception)
    update!(
      status: :error,
      payload_error: {
        exception: exception.class.name,
        message: exception.message,
        backtrace: exception.backtrace
      }
    )
  end
end

# == Schema Information
#
# Table name: nostr_events
# Database name: primary
#
#  id               :integer          not null, primary key
#  identifier       :string           not null
#  event_identifier :string
#  payload_event    :json             not null
#  payload_response :json             not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  published_on     :date             not null
#  status           :integer          default("pending"), not null
#  payload_error    :json             not null
#
# Indexes
#
#  index_nostr_events_on_event_identifier  (event_identifier) UNIQUE
#  index_nostr_events_on_identifier        (identifier) UNIQUE
#  index_nostr_events_on_published_on      (published_on)
#
