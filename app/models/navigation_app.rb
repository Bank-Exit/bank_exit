# URLs of the navigation apps which compute an itinerary themselves.
#
# The coordinates are `[latitude, longitude]` arrays.
module NavigationApp
  # Identifier => name of each navigation app.
  NAMES = { 'osmand' => 'OsmAnd', 'mappy' => 'Mappy', 'google_maps' => 'Google Maps' }.freeze

  module_function

  # @param app [String] a key of {NAMES}
  # @param start [Array<Float>]
  # @param finish [Array<Float>]
  # @return [String]
  def itinerary_url(app, start, finish)
    case app
    when 'osmand' then osmand_url(start, finish)
    when 'mappy' then mappy_url(start, finish)
    when 'google_maps' then google_maps_url(start, finish)
    else raise ArgumentError, "unknown navigation app: #{app}"
    end
  end

  def google_maps_url(start, finish)
    query = {
      api: 1,
      origin: start.join(','),
      destination: finish.join(','),
      travelmode: 'driving'
    }.to_query

    "https://www.google.com/maps/dir/?#{query}"
  end

  def osmand_url(start, finish)
    query = {
      start: start.join(','),
      finish: finish.join(','),
      profile: 'car'
    }.to_query

    "https://osmand.net/map/?#{query}"
  end

  # Mappy does not document this URL: it was checked on fr.mappy.com, which
  # geocodes both coordinates and computes the route by car. Without start, it
  # shows its home page.
  def mappy_url(start, finish)
    "https://fr.mappy.com/itineraire#/recherche/#{start.join(',')}/#{finish.join(',')}"
  end
end
