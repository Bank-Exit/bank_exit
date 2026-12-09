class AddMissingIndexesToMerchants < ActiveRecord::Migration[8.1]
  def change
    add_index :merchants, :deleted_at
    add_index :merchants, :original_identifier, unique: true
    add_index :merchants, :created_at
    add_index :merchants, :updated_at
    add_index :merchants, :last_survey_on
  end
end
