class AddRetriesCountToMerchantSyncSteps < ActiveRecord::Migration[8.1]
  def change
    add_column :merchant_sync_steps, :retries_count, :integer, null: false, default: 0
  end
end
