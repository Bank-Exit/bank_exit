# This class acts as a model (not related to the database)
# to interact more elegantly with the Glossary data.
class Glossary
  include ActiveModel::Model
  include ActiveModel::Attributes
  include YamlLoadable

  attribute :letter, :string
  attribute :acronym, :string
  attribute :original_full_title, :string
  attribute :translated_full_title, :string
  attribute :description, default: -> { [] }

  def self.load_from_yaml_file
    yaml_data = load_yaml("db/yaml/#{I18n.locale}/glossaries.#{I18n.locale}.yml")

    terms = []

    yaml_data.each do |group|
      group.each do |letter, entries|
        entries.each do |entry|
          terms << new(letter: letter, **entry)
        end
      end
    end

    terms
  end

  # @return [Glossary, nil] the term of the current locale
  def self.find_by(acronym:)
    load_from_yaml_file.find { it.acronym == acronym }
  end

  # @return [Hash{String => Array<ArticleDecorator>}] articles marking each
  #   term, by acronym
  def self.articles_by_acronym
    articles = [Project, Blog, Tutorial].flat_map { it.all(decorate: true) }

    articles.each_with_object({}) do |article, articles_by_acronym|
      article.glossary_acronyms.each do |acronym|
        (articles_by_acronym[acronym] ||= []) << article
      end
    end
  end

  # @return [Array<String>] full titles of the term, original then translated
  def alternate_names
    [original_full_title, translated_full_title].compact_blank
  end
end
