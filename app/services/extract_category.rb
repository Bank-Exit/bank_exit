class ExtractCategory < ApplicationService
  # Category => categories found on OpenStreetMap sharing its exact meaning.
  ALIASES_BY_CATEGORY = YAML.load_file(Rails.root.join('db/yaml/category_aliases.yml')).freeze

  CATEGORIES_BY_ALIAS = ALIASES_BY_CATEGORY.each_with_object({}) do |(category, aliases), categories|
    aliases.each { |category_alias| categories[category_alias] = category }
  end.freeze

  # OpenStreetMap keys holding the category, by priority.
  CATEGORY_KEYS = %w[
    healthcare:speciality healthcare amenity amenity_1 amenity_2 craft office sport shop tourism leisure aeroway
    attraction residential education
  ].freeze

  attr_reader :properties

  def initialize(properties)
    @properties = properties
  end

  def call
    category = properties.values_at(*CATEGORY_KEYS).find(&:present?)

    return if category.blank?

    # Some merchants have multiple categories. Only keep first
    category = category.split(';').first
                       .split(',').first

    # Merge categories sharing the same meaning.
    CATEGORIES_BY_ALIAS.fetch(category, category)
  end
end
