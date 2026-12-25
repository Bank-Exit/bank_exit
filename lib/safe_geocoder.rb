# Geocodes when a failure of the service must not be an error, e.g. while a
# visitor is waiting. {GeocodeJob} calls Geocoder itself, to try again.
#
#   SafeGeocoder.search('Paris').first&.coordinates
class SafeGeocoder
  # Raised by Geocoder, see `always_raise` in its initializer.
  ERRORS = [
    Geocoder::Error, Timeout::Error, SocketError, SystemCallError, OpenSSL::SSL::SSLError
  ].freeze

  # @param query [String, Array(Float, Float)] address, or latitude and longitude
  # @return [Array<Geocoder::Result::Base>] empty when the service fails
  def self.search(query, **)
    Geocoder.search(query, **)
  rescue *ERRORS => e
    # Without the message, which could hold the address of the visitor.
    Rails.logger.warn { "[#{name}] #{e.class}" }
    []
  end
end
