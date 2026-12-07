module Charts
  # Values of a bar or column chart, with their size relative to the highest.
  #
  #   Charts::Series.new([['Bar', 2], ['Cafe', 4]]).ranked_points.first
  #   # => #<data label="Cafe", value=4, ratio=1.0, key=nil>
  class Series
    MAX_TICKS = 5

    Point = Data.define(:label, :value, :ratio, :key)
    Tick = Data.define(:label, :size)

    # @param data [Hash, Array<Array>] values by label, followed in an array by
    #   an optional key identifying the point, e.g. `['Café', 4, 'cafe']`
    # @param max [Numeric, nil] highest value, when it is the one of another series
    def initialize(data, max: nil)
      @data = data.to_a
      @max = max
    end

    delegate :empty?, to: :@data

    # Whether there is nothing to show by day, as the days without any record
    # are filled with zeros. Also true without data.
    def zero?
      @data.all? { |_, value| value.zero? }
    end

    def points
      @points ||= @data.map do |label, value, key|
        Point.new(label: label, value: value, ratio: ratio(value), key: key)
      end
    end

    def ranked_points
      points.sort_by.with_index { |point, index| [-point.value, index] }
    end

    # Ranked points to show, then the ones to collapse as they are below the
    # minimum. Nothing is collapsed when there would be no other point to show.
    #
    # @param minimum [Integer, nil]
    # @return [Array(Array<Point>, Array<Point>)]
    def collapsible_points(minimum)
      shown, collapsed = ranked_points.partition { |point| point.value >= minimum.to_i }

      shown.empty? ? [collapsed, []] : [shown, collapsed]
    end

    # Labels of the horizontal axis, each one covering `size` points. The last
    # one is blank when it covers fewer points, its label could be cut.
    def ticks
      step = (points.size / MAX_TICKS.to_f).ceil
      return [] if step.zero?

      points.each_slice(step).map do |slice|
        label = slice.first.label if slice.size == step

        Tick.new(label: label, size: slice.size)
      end
    end

    def max
      @max ||= @data.map(&:second).max
    end

    private

    def ratio(value)
      max.zero? ? 0.0 : (value / max.to_f).round(4)
    end
  end
end
