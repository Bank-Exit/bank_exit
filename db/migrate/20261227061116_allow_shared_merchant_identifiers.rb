class AllowSharedMerchantIdentifiers < ActiveRecord::Migration[8.1]
  def change
    remove_index :merchants, :identifier, unique: true
    add_index :merchants, :identifier
  end
end
