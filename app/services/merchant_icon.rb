class MerchantIcon < ApplicationService
  DEFAULT_ICON = 'local_activity'.freeze

  # Icon of `public/map/spritesheet.svg` => categories stored on merchants.
  CATEGORIES_BY_ICON = YAML.load_file(Rails.root.join('db/yaml/category_icons.yml')).freeze

  ICONS_BY_CATEGORY = CATEGORIES_BY_ICON.each_with_object({}) do |(icon, categories), icons|
    categories.each { |category| icons[category] = icon }
  end.freeze

  attr_reader :category

  def initialize(category)
    @category = category.to_s
  end

  def call
    ICONS_BY_CATEGORY.fetch(category, DEFAULT_ICON)
  end
end
