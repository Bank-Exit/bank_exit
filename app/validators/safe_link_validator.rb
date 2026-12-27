# Validates that a link has no scheme, or only an allowed one.
class SafeLinkValidator < ActiveModel::EachValidator
  SAFE_SCHEMES = %w[http https].freeze

  # Browsers ignore leading control characters and spaces, and tabs or new
  # lines anywhere, when parsing an URL (e.g. "java\tscript:").
  def self.safe?(value, schemes: SAFE_SCHEMES)
    url = value.to_s.gsub(/[\t\n\r]/, '').sub(/\A[\x00-\x20]+/, '')
    scheme = url[/\A([a-z][a-z\d+.-]*):/i, 1]

    scheme.nil? || scheme.downcase.in?(schemes)
  end

  def validate_each(record, attribute, value)
    return if value.blank?
    return if self.class.safe?(value)

    record.errors.add(attribute, options[:message] || :invalid_url)
  end
end
