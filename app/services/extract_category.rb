class ExtractCategory < ApplicationService
  # Category => categories found on OpenStreetMap sharing its exact meaning.
  ALIASES_BY_CATEGORY = YAML.load_file(Rails.root.join('db/yaml/category_aliases.yml')).freeze

  CATEGORIES_BY_ALIAS = ALIASES_BY_CATEGORY.each_with_object({}) do |(category, aliases), categories|
    aliases.each { |category_alias| categories[category_alias] = category }
  end.freeze

  # OpenStreetMap keys holding the category, by priority.
  CATEGORY_KEYS = %w[
    healthcare:speciality healthcare amenity amenity_1 amenity_2 craft office sport shop tourism leisure aeroway
    attraction residential education category
  ].freeze

  # Characters of a category, such as `fast_food` or `clínica médica`. A free
  # text, such as a list of specialities written with bullets and periods,
  # is not a category: the next key is read instead.
  CATEGORY_FORMAT = %r{\A[\p{L}\p{M}\p{N}_\-/&': ]+\z}

  attr_reader :properties

  def initialize(properties)
    @properties = properties
  end

  def call
    values = properties.values_at(*CATEGORY_KEYS).compact_blank
    categories = values.map { first_category(it) }

    categories.find { CATEGORY_FORMAT.match?(it.to_s) }
  end

  private

  # Some merchants have multiple categories: only keep the first one, merged
  # with the categories sharing the same meaning.
  def first_category(value)
    category = value.split(';').first.to_s.split(',').first.to_s.strip

    CATEGORIES_BY_ALIAS.fetch(category, category)
  end
end
