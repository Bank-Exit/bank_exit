class SecureCacheStore < Geocoder::CacheStore::Generic
  # `Generic#write` ignores the expiration.
  def write(query, value)
    key = generate_cache_key(query)
    store.write(key, value, expires_in: config[:expiration])
  end

  def read(query)
    key = generate_cache_key(query)
    super(key)
  end

  def remove(query)
    key = generate_cache_key(query)
    super(key)
  end

  private

  # Hashes the query (an address or an IP) with a secret key: a plain hash of
  # an IP could be reversed by hashing every IPv4 address.
  def generate_cache_key(query)
    key = Rails.application.key_generator.generate_key('geocoder_cache')
    digest = OpenSSL::HMAC.hexdigest('SHA256', key, query.to_s)

    "geocoder:#{digest}"
  end
end

Rails.application.config.to_prepare do
  Geocoder.configure(
    lookup: :nominatim,
    http_headers: {
      'User-Agent' => Setting::BANK_EXIT_DEFAULT_USER_AGENT
    },
    use_https: true,
    # Called while the visitor is waiting, like {GithubAPI} and {OSRMRouterAPI}.
    timeout: 10,
    # By default, a failure is the same as a place not found, see {SafeGeocoder}.
    always_raise: :all,
    cache: SecureCacheStore.new(Rails.cache, { expiration: 10.minutes })
  )
end
