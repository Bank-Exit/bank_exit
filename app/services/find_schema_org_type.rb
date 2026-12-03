class FindSchemaOrgType < ApplicationService
  DEFAULT_TYPE = 'LocalBusiness'.freeze

  # schema.org type => merchant and directory categories.
  CATEGORIES_BY_TYPE = YAML.load_file(Rails.root.join('db/yaml/category_schema_org_types.yml')).freeze

  TYPES_BY_CATEGORY = CATEGORIES_BY_TYPE.each_with_object({}) do |(type, categories), types|
    categories.each { |category| types[category] = type }
  end.freeze

  attr_reader :category

  def initialize(category)
    @category = category.to_s
  end

  def call
    TYPES_BY_CATEGORY.fetch(category, DEFAULT_TYPE)
  end
end
