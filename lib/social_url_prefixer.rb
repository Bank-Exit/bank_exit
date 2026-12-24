# Normalizes a social network contact (handle or URL) for a given platform.
#
#   SocialUrlPrefixer.call(:instagram, '@osm')                        # => "https://instagram.com/osm"
#   SocialUrlPrefixer.call(:twitter, 'twitter.com/osm?utm_source=x')  # => "https://x.com/osm"
#   SocialUrlPrefixer.call(:signal, '+33612345678?foo=bar')           # => "+33612345678"
#
# A plain handle is turned into a profile URL using the platform prefix.
# An URL is forced to https, cleaned from its query parameters (except
# essential ones) and moved to the current host of its platform.
class SocialUrlPrefixer
  # Single source of truth for platforms specificities:
  #
  # - prefix:       prepended to a plain handle to build the profile URL
  # - params:       query parameters kept when cleaning an URL
  # - other_hosts:  other hosts belonging to the platform, kept as is
  # - legacy_hosts: former hosts of the platform, rewritten to the prefix host
  # - aliases:      former platform names (e.g. OSM tags, contact roles)
  # - handle_only:  value is never converted to an URL
  # - handle_after: what precedes the handle in an URL that cannot be cleaned
  #                 as a web page (e.g. handle in the fragment)
  PLATFORMS = {
    'facebook' => { prefix: 'https://facebook.com/', params: %w[id] },
    'x' => { prefix: 'https://x.com/', aliases: %w[twitter], legacy_hosts: %w[twitter.com] },
    'instagram' => { prefix: 'https://instagram.com/' },
    'youtube' => { prefix: 'https://youtube.com/', params: %w[v], other_hosts: %w[youtu.be] },
    'tiktok' => { prefix: 'https://tiktok.com/@' },
    'telegram' => { prefix: 'https://t.me/' },
    'matrix' => { prefix: 'https://matrix.to/#/', handle_after: 'matrix.to/#/' },
    'jabber' => { prefix: 'xmpp:', handle_after: 'xmpp:' },
    'linkedin' => { prefix: 'https://linkedin.com/in/' },
    'tripadvisor' => { prefix: 'https://tripadvisor.com/Profile/' },
    'odysee' => { prefix: 'https://odysee.com/@' },
    'crowdbunker' => { prefix: 'https://crowdbunker.com/@' },
    'francelibretv' => { prefix: 'https://francelibre.tv/@' },
    'nostr' => { prefix: 'https://njump.to/' },
    'session' => { handle_only: true },
    'signal' => { handle_only: true }
  }.freeze

  URL_SCHEME = %r{\A(https?:)?//}

  class << self
    # @param platform [String, Symbol] platform name or alias (e.g. :twitter)
    # @param value [String] a handle or an URL
    # @return [String, nil] nil when value is blank
    def call(platform, value)
      return if value.blank?

      config = config_for(platform)
      value = value.to_s.strip

      return clean_handle(value) if config[:handle_only]
      return rebuild_url(value, config) if handle_in_url?(value, config)
      return normalize_url(value, config) if url_like?(value)

      "#{config[:prefix]}#{clean_handle(value)}"
    end

    def url_like?(value)
      return false if value.blank?
      return true if URL_SCHEME.match?(value)

      known_domains.any? { value.downcase.include?(it) }
    end

    # Hosts of every platform, used to detect an URL without scheme.
    def known_domains
      @known_domains ||= PLATFORMS.values.flat_map do |config|
        [prefix_host(config), *config[:other_hosts], *config[:legacy_hosts]]
      end.compact.uniq
    end

    private

    def config_for(platform)
      name = platform.to_s.downcase

      PLATFORMS.fetch(aliases.fetch(name, name), {})
    end

    def handle_in_url?(value, config)
      config[:handle_after].present? && value.include?(config[:handle_after])
    end

    def rebuild_url(url, config)
      handle = url.split(config[:handle_after], 2).last

      "#{config[:prefix]}#{handle.split('?').first}"
    end

    def normalize_url(url, config)
      url = "https://#{url}" unless URL_SCHEME.match?(url)
      uri = parse_uri(url)
      return url unless uri&.host

      base = "https://#{current_host(uri.host)}#{uri.path.delete_suffix('/')}"
      query = essential_query(uri, config[:params])

      query.empty? ? base : "#{base}?#{query}"
    end

    # A leading `#` is kept, as it belongs to the name of a Matrix room.
    def clean_handle(value)
      value.strip.delete_prefix('@').split(/\?|(?<!\A)#/).first
    end

    def essential_query(uri, params)
      return '' if params.blank?

      pairs = URI.decode_www_form(uri.query.to_s)

      params.filter_map { |key| pairs.assoc(key)&.join('=') }.join('&')
    end

    def parse_uri(url)
      URI.parse(url)
    rescue URI::Error
      nil
    end

    def prefix_host(config)
      parse_uri(config[:prefix])&.host if config[:prefix]
    end

    # e.g. "twitter.com" => "x.com"
    def current_host(host)
      legacy_hosts.fetch(host, host)
    end

    # e.g. { "twitter" => "x" }
    def aliases
      @aliases ||= PLATFORMS.each_with_object({}) do |(name, config), result|
        config[:aliases]&.each { result[it] = name }
      end
    end

    # e.g. { "twitter.com" => "x.com" }
    def legacy_hosts
      @legacy_hosts ||= PLATFORMS.each_value.with_object({}) do |config, result|
        config[:legacy_hosts]&.each { result[it] = prefix_host(config) }
      end
    end
  end
end
