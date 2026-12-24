# An `@` is only refused before the host, as in an email: the profiles of several
# social networks have one in their path (e.g. `youtube.com/@name`).
class UrlValidator < ActiveModel::EachValidator
  # Letters only, or an internationalized one in Punycode (e.g. `xn--p1ai`).
  TLD_REGEXP = /\A(?:[a-z]{2,63}|xn--[a-z0-9-]{1,59})\z/i
  private_constant :TLD_REGEXP

  def validate_each(record, attribute, value)
    return if value.blank?

    uri = parse_uri(value)
    return if uri && uri.userinfo.nil? && uri.host.present? && valid_tld?(uri.host)

    record.errors.add(attribute, options[:message] || :invalid_url)
  end

  private

  def parse_uri(value)
    value = "http://#{value}" unless %r{\Ahttps?://}i.match?(value)
    URI.parse(value)
  rescue URI::InvalidURIError
    nil
  end

  def valid_tld?(host)
    parts = host.to_s.split('.')

    tld = parts.last
    tld.present? && tld.match?(TLD_REGEXP) && parts.size > 1
  end
end
