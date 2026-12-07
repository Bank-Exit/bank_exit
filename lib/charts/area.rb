module Charts
  # Coordinates of an area chart, in a `0 0 100 100` SVG view box. Points are
  # placed at their real distance on the horizontal axis.
  #
  #   Charts::Area.new({ 2000 => 5, 2010 => 10 }).line
  #   # => "0.0,50.0 100.0,0.0"
  class Area
    Point = Data.define(:label, :value, :x, :y)

    # @param data [Hash{Integer => Numeric}] values by year, in order
    def initialize(data)
      @data = data
    end

    delegate :empty?, to: :@data

    # `x` and `y` are percentages from the top left corner.
    def points
      @points ||= Series.new(@data).points.map do |point|
        Point.new(
          label: point.label,
          value: point.value,
          x: x(point.label),
          y: (100 - (point.ratio * 100)).round(2)
        )
      end
    end

    def line
      points.map { |point| "#{point.x},#{point.y}" }.join(' ')
    end

    # The line, closed along the horizontal axis.
    def polygon
      "#{points.first.x},100 #{line} #{points.last.x},100"
    end

    private

    def x(year)
      first, last = @data.keys.minmax
      return 50.0 if first == last

      ((year - first) * 100.0 / (last - first)).round(2)
    end
  end
end
