# Request given to `ActiveAnalytics`, with the coordinates removed from the map
# URLs: each position would otherwise be recorded as another page.
#
# @example
#   /fr/map/12/48.85/2.35 #=> /fr/map
class AnalyticsRequest < SimpleDelegator
  # Zoom, latitude and longitude ending the path, before the query string.
  MAP_COORDINATES = %r{(?<=/map)(/[+-]?[\d.]+){1,3}/?(?=\?|\z)}

  def path
    super.sub(MAP_COORDINATES, '')
  end

  def referrer
    super&.sub(MAP_COORDINATES, '')
  end
end
