module Charts
  # Values of several series sharing the same columns, as a table.
  #
  #   heatmap = Charts::Heatmap.new({ ['France', '1 Jan', 'FR'] => 3 })
  #   heatmap.columns # => ['1 Jan']
  #   heatmap.rows # => [#<data label="France", key="FR", cells=[...]>]
  class Heatmap
    Row = Data.define(:label, :key, :cells)

    # @param data [Hash{Array => Integer}] values by row and column, followed
    #   by an optional key identifying the row. Every row has the same columns.
    def initialize(data)
      @data = data
    end

    delegate :empty?, to: :@data

    def columns
      @data.keys.map(&:second).uniq
    end

    # The cells are the points of the row, see {Series::Point}.
    def rows
      @rows ||= Series.new(@data).points
                      .group_by { |point| point.label.values_at(0, 2) }
                      .map { |(label, key), cells| Row.new(label: label, key: key, cells: cells) }
    end
  end
end
