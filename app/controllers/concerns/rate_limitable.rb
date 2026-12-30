module RateLimitable
  extend ActiveSupport::Concern

  private

  # Hashes the IP with a secret key: a plain hash could be reversed by
  # hashing every IPv4 address.
  def hashed_ip
    key = Rails.application.key_generator.generate_key('hashed_ip')

    OpenSSL::HMAC.hexdigest('SHA256', key, request.remote_ip)
  end
end
