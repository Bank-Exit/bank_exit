# The events become a standalone history: the data read from their merchant
# sync is copied before the link is removed.
class AddDailyPublicationToNostrEvents < ActiveRecord::Migration[8.1]
  # Values of the enums of the application when this migration was written.
  SUCCESS = 1
  ERROR = 2
  PUBLISH_TO_NOSTR_STEP = 10

  # Independent of the application models, which may change.
  class MigrationNostrEvent < ActiveRecord::Base
    self.table_name = 'nostr_events'
  end

  class MigrationMerchantSync < ActiveRecord::Base
    self.table_name = 'merchant_syncs'
  end

  class MigrationMerchantSyncStep < ActiveRecord::Base
    self.table_name = 'merchant_sync_steps'
  end

  def up
    add_column :nostr_events, :published_on, :date
    add_column :nostr_events, :status, :integer, null: false, default: 0
    add_column :nostr_events, :payload_error, :json, null: false, default: {}

    MigrationNostrEvent.reset_column_information
    MigrationNostrEvent.find_each { copy_sync_data(it) }

    change_column_null :nostr_events, :published_on, false
    # Not unique: several syncs of the same day may have been published.
    add_index :nostr_events, :published_on

    remove_index :nostr_events, name: :index_nostr_events_on_nostr_eventable
    remove_column :nostr_events, :nostr_eventable_type
    remove_column :nostr_events, :nostr_eventable_id
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end

  private

  def copy_sync_data(nostr_event)
    merchant_sync = MigrationMerchantSync.find_by(id: nostr_event.nostr_eventable_id)
    published_at = merchant_sync&.started_at || nostr_event.created_at
    # Only the events accepted by a relay have an event identifier.
    published = nostr_event.event_identifier.present?

    nostr_event.update_columns(
      published_on: published_at.in_time_zone.to_date,
      status: published ? SUCCESS : ERROR,
      payload_error: published ? {} : publication_error(merchant_sync)
    )
  end

  def publication_error(merchant_sync)
    return {} unless merchant_sync

    failed_step = MigrationMerchantSyncStep.where(
      merchant_sync_id: merchant_sync.id,
      step: PUBLISH_TO_NOSTR_STEP,
      status: ERROR
    ).last

    failed_step&.payload_error || {}
  end
end
