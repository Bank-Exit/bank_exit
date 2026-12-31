# Adds the Portuguese columns for the Mobility :column backend on merchants.
# The `pt` locale is already in `I18n.available_locales`, so Mobility's
# locale accessors pick it up as soon as the columns exist. Columns stay nil
# until the OSM `name:pt` / `description:pt` keys are synced; reads fall back
# on the English column through I18n fallbacks.
class AddPortugueseColumnsToMerchants < ActiveRecord::Migration[8.1]
  def change
    add_column :merchants, :name_pt, :string
    add_column :merchants, :description_pt, :text
  end
end
