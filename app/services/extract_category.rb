class ExtractCategory < ApplicationService
  # Category => categories found on OpenStreetMap sharing its exact meaning.
  ALIASES_BY_CATEGORY = YAML.load_file(Rails.root.join('db/yaml/category_aliases.yml')).freeze

  CATEGORIES_BY_ALIAS = ALIASES_BY_CATEGORY.each_with_object({}) do |(category, aliases), categories|
    aliases.each { |category_alias| categories[category_alias] = category }
  end.freeze

  attr_reader :properties

  def initialize(properties)
    @properties = properties
  end

  def call
    category = properties['healthcare:speciality'].presence ||
               properties['healthcare'].presence ||
               properties['amenity'].presence ||
               properties['amenity_1'].presence ||
               properties['amenity_2'].presence ||
               properties['craft'].presence ||
               properties['office'].presence ||
               properties['sport'].presence ||
               properties['shop'].presence ||
               properties['tourism'].presence ||
               properties['leisure'].presence ||
               properties['aeroway'].presence ||
               properties['attraction'].presence ||
               properties['residential'].presence ||
               properties['education'].presence

    return if category.blank?

    # Some merchants have multiple categories. Only keep first
    category = category.split(';').first
                       .split(',').first

    # Merge categories sharing the same meaning.
    CATEGORIES_BY_ALIAS.fetch(category, category)
  end
end
