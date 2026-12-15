# Finds the time zone of a place from its country and coordinates.
#
#   TimeZoneFinder.call('ES', 28.1, -15.4) # => "Atlantic/Canary"
#   TimeZoneFinder.call('FR', nil, nil)    # => "Europe/Paris"
#
# In a country with several time zones, it picks the one whose main city is
# the closest. It is right for the islands and the remote territories, but
# may be wrong near the border between two zones of a large country (e.g. the
# United States, Brazil or Russia).
class TimeZoneFinder
  # @param country [String, nil] ISO 3166-1 alpha-2 code
  # @param latitude [Numeric, nil]
  # @param longitude [Numeric, nil]
  # @return [String, nil] IANA identifier, `nil` when the country is unknown,
  #   or has several time zones and the coordinates are missing
  def self.call(country, latitude, longitude)
    new(country, latitude, longitude).call
  end

  def initialize(country, latitude, longitude)
    @country = country.to_s.upcase
    @latitude = latitude&.to_f
    @longitude = longitude&.to_f
  end

  def call
    zones = TZInfo::Country.get(country).zone_info
    return zones.first&.identifier unless zones.many?
    return if latitude.nil? || longitude.nil?

    zones.min_by { distance_to(it) }.identifier
  rescue TZInfo::InvalidCountryCode
    nil
  end

  private

  attr_reader :country, :latitude, :longitude

  # Squared equirectangular distance: precise enough to compare the cities
  # of a country, and right across the 180th meridian.
  #
  # @param zone [TZInfo::CountryTimezone]
  def distance_to(zone)
    longitude_delta = ((zone.longitude.to_f - longitude + 540) % 360) - 180
    mean_latitude = (zone.latitude.to_f + latitude) / 2
    x = longitude_delta * Math.cos(mean_latitude * Math::PI / 180)
    y = zone.latitude.to_f - latitude

    (x**2) + (y**2)
  end
end
