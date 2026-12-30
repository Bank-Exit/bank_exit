# Computes a URL slug from the localized `name` attribute, so URLs are
# localized for SEO.
#
# Latin accents are transliterated to ASCII (`Café` → `cafe`), as recommended
# for URLs. Non-Latin scripts (Japanese, Chinese, Arabic...) are preserved
# when `parameterize` would return an empty slug, as transliterating them
# would erase the name entirely.
module Sluggable
  extend ActiveSupport::Concern

  # @return [String] slug of the name in the current locale
  def slug
    self.class.slugify(name)
  end

  class_methods do
    # Slugifies a text for use in URLs. Transliterates Latin accents to ASCII
    # and falls back on preserving Unicode letters and digits when the result
    # would be empty (non-Latin scripts).
    #
    # @param text [String, nil]
    # @return [String]
    def slugify(text)
      slug = text.to_s.parameterize
      return slug if slug.present?

      text.to_s.strip.downcase.gsub(/[^\p{L}\p{N}]+/, '-').gsub(/\A-+|-+\z/, '')
    end
  end
end
