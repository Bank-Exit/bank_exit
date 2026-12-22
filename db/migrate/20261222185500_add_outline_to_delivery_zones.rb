class AddOutlineToDeliveryZones < ActiveRecord::Migration[8.1]
  def change
    add_column :delivery_zones, :outline, :json
  end
end
