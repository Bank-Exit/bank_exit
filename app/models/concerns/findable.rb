module Findable
  extend ActiveSupport::Concern

  included do
    attribute :missing_content_for_locale, :boolean, default: false
  end

  class_methods do
    def all
      rows_for(I18n.locale).map do |cached_row|
        # Duplicate cached rows so that records never share mutable state.
        new(cached_row.deep_dup)
      end
    end

    def find(identifier)
      record = all.find { it.identifier == identifier }

      raise ActiveRecord::RecordNotFound unless record

      record
    end

    def find_all(identifiers)
      all.select { it.identifier.in?(identifiers) }
    end

    def by_query(query)
      regex = /#{Regexp.escape(query)}/i
      texts = searchable_texts_for(I18n.locale)

      all.select do |article|
        article.title.match?(regex) || texts[article.identifier].match?(regex)
      end
    end

    # @return [Boolean] false when the row comes from the default locale
    def row_in?(locale, identifier)
      rows_for(locale).any? do |row|
        row['identifier'] == identifier && !row['missing_content_for_locale']
      end
    end

    def neighbors(record)
      records = all
      index = records.index { it.identifier == record.identifier }

      return [nil, nil] unless index

      [
        index.positive? ? records[index - 1] : nil,
        index < records.length - 1 ? records[index + 1] : nil
      ]
    end

    private

    # Plain text of the rendered articles, by identifier, searched by
    # {by_query}. Cached per class and per locale, as rendering every article
    # on each search is slow.
    #
    # @return [Hash{String => String}]
    def searchable_texts_for(locale)
      cache_key = [locale, views_updated_at]

      @searchable_texts_by_locale ||= Concurrent::Map.new
      @searchable_texts_by_locale.compute_if_absent(cache_key) { build_searchable_texts.freeze }
    end

    # Only read when code reloading is enabled, to pick up the edited articles.
    # A change in the YAML files or in the code reloads the class, which
    # empties its cache.
    #
    # @return [Time, nil] last change in the views of the articles
    def views_updated_at
      return unless Rails.application.config.enable_reloading

      Rails.root.glob("app/views/#{model_name.plural}/**/*").map(&:mtime).max
    end

    def build_searchable_texts
      helpers = ActionController::Base.helpers

      all.to_h do |article|
        [article.identifier, helpers.sanitize(article.render_template, tags: []).freeze]
      end
    end

    # Parsed YAML rows are cached per class and per locale, as these files
    # only change on deploy. The cache is skipped when code reloading is
    # enabled so that YAML edits are picked up in development.
    def rows_for(locale)
      return load_rows_for(locale) if Rails.application.config.enable_reloading

      @rows_by_locale ||= Concurrent::Map.new
      @rows_by_locale.compute_if_absent(locale) { load_rows_for(locale).freeze }
    end

    def load_rows_for(locale)
      default_data = load_yaml_for(I18n.default_locale)
      return default_data if locale == I18n.default_locale

      missing_row = ->(row) { row.merge('missing_content_for_locale' => true) }

      data = load_optional_yaml_for(locale)
      return default_data.map(&missing_row) if data.nil?

      # Inject missing content from default locale if contents
      # are not all present.
      identifiers = data.pluck('identifier')
      data + default_data.reject { it['identifier'].in?(identifiers) }.map(&missing_row)
    end

    # @return [Array<Hash>, nil] nil when there is no file for this locale
    def load_optional_yaml_for(locale)
      load_yaml_for(locale)
    rescue Errno::ENOENT
      nil
    end

    def load_yaml_for(locale)
      folder = name.underscore.pluralize.downcase

      YAML.load_file(
        "db/yaml/#{locale}/#{folder}.#{locale}.yml",
        permitted_classes: [Date]
      )
    end
  end
end
