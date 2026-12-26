class AddNostrOptionsToSettings < ActiveRecord::Migration[8.1]
  # Independent from the model of the application, which can change later.
  class Setting < ActiveRecord::Base
    self.table_name = 'settings'
  end

  def change
    change_table :settings, bulk: true do |t|
      t.json :nostr_relays, null: false, default: []
      t.string :nostr_base_url, null: false, default: 'https://njump.to'
    end

    # Keeps the values configured until now by the environment.
    up_only do
      Setting.reset_column_information
      Setting.update_all(
        nostr_relays: ENV.fetch('NOSTR_RELAYS_URLS', '').split(';').map(&:strip).compact_blank,
        nostr_base_url: ENV.fetch('NOSTR_BASE_URL', 'https://njump.to')
      )
    end
  end
end
