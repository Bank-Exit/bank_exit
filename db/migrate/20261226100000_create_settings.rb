class CreateSettings < ActiveRecord::Migration[8.1]
  # Independent from the model of the application, which can change later.
  class Setting < ActiveRecord::Base
    self.table_name = 'settings'
  end

  def change
    create_table :settings do |t|
      t.boolean :merchants_sync_enabled, null: false, default: true
      t.integer :merchants_sync_delay, null: false, default: 10 # minutes

      t.integer :map_zoom, null: false, default: 5
      t.float :map_latitude, null: false, default: 45.7831
      t.float :map_longitude, null: false, default: 3.0824
      t.string :map_view, null: false, default: 'keep'
      t.boolean :map_gesture_handling, null: false, default: false

      t.string :embed_theme, null: false, default: 'light'
      t.string :embed_country
      t.string :embed_continent
      t.json :embed_coins, null: false, default: []
      t.boolean :embed_gesture_handling, null: false, default: true
      t.boolean :embed_fit_bounds, null: false, default: false
      t.boolean :embed_clusters, null: false, default: true
      t.boolean :embed_attribution, null: false, default: true

      t.boolean :comments_enabled, null: false, default: false
      t.boolean :analytics_enabled, null: false, default: false
      t.boolean :snowflakes_enabled, null: false, default: false
      t.boolean :nostr_enabled, null: false, default: false
      t.boolean :github_enabled, null: false, default: false
      t.boolean :ribbon_enabled, null: false, default: false

      t.timestamps
    end

    # The application needs this only row to run. It keeps the features enabled
    # until now by `config/features.yml`.
    up_only do
      Setting.create!(
        Rails.configuration.x.features.to_h do |feature, options|
          ["#{feature}_enabled", options[:enabled].presence || false]
        end
      )
    end
  end
end
