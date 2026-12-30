# The name becomes localized through Mobility (backend :column): one
# `name_<locale>` column per locale, filled with the matching OSM
# `name:<locale>` key only. Columns without their own key stay nil and
# fall back on the English column at read time (I18n fallbacks).
#
# The former `name` column held a single plain text: it is copied into
# the English column only, then removed. The original OSM `name` key
# remains available in `raw_feature`.
class AddLocalizedNamesToMerchants < ActiveRecord::Migration[8.1]
  # Locales of the application when this migration was written.
  LOCALES = %w[en fr es de it].freeze

  # Independent of the application models, which may change.
  class MigrationMerchant < ActiveRecord::Base
    self.table_name = 'merchants'
  end

  def up
    LOCALES.each { |locale| add_column :merchants, :"name_#{locale}", :string }

    MigrationMerchant.reset_column_information
    MigrationMerchant.where.not(name: nil).find_each do |merchant|
      merchant.update_columns(name_en: merchant.name)
    end

    remove_index :merchants, :name
    remove_column :merchants, :name

    add_index :merchants, :name_en
  end

  def down
    add_column :merchants, :name, :string

    MigrationMerchant.reset_column_information
    MigrationMerchant.find_each do |merchant|
      # Only one text survives the rollback: the first present column,
      # English first.
      text = LOCALES.filter_map do |locale|
        merchant.read_attribute(:"name_#{locale}")
      end.first
      merchant.update_columns(name: text)
    end

    remove_index :merchants, :name_en
    LOCALES.each { |locale| remove_column :merchants, :"name_#{locale}" }

    add_index :merchants, :name
  end
end
