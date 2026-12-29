# The description becomes localized through Mobility (backend :column): one
# `description_<locale>` column per locale, filled with the matching OSM
# `description:<locale>` key only. Columns without their own key stay nil and
# fall back on the English column at read time (I18n fallbacks).
#
# The former `description` column held a single plain text: it is copied into
# the English column only, then removed.
class AddLocalizedDescriptionsToMerchants < ActiveRecord::Migration[8.1]
  # Locales of the application when this migration was written.
  LOCALES = %w[en fr es de it].freeze

  # Independent of the application models, which may change.
  class MigrationMerchant < ActiveRecord::Base
    self.table_name = 'merchants'
  end

  def up
    LOCALES.each { |locale| add_column :merchants, :"description_#{locale}", :text }

    MigrationMerchant.reset_column_information
    MigrationMerchant.where.not(description: nil).find_each do |merchant|
      merchant.update_columns(description_en: merchant.description)
    end

    remove_column :merchants, :description
  end

  def down
    add_column :merchants, :description, :text

    MigrationMerchant.reset_column_information
    MigrationMerchant.find_each do |merchant|
      # Only one text survives the rollback: the first present column,
      # English first.
      text = LOCALES.filter_map do |locale|
        merchant.read_attribute(:"description_#{locale}")
      end.first
      merchant.update_columns(description: text)
    end

    LOCALES.each { |locale| remove_column :merchants, :"description_#{locale}" }
  end
end
