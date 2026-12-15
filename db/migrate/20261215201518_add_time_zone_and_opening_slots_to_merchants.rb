class AddTimeZoneAndOpeningSlotsToMerchants < ActiveRecord::Migration[8.1]
  def change
    add_column :merchants, :time_zone, :string
    add_column :merchants, :opening_slots, :json
    add_index :merchants, :time_zone
  end
end
