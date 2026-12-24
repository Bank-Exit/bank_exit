module Charts
  # Values by day, as one column by week and one row by day of the week.
  #
  # @example
  #   Charts::Calendar.new({ Date.new(2026, 12, 23) => 4, Date.new(2026, 12, 24) => 0 })
  class Calendar
    Day = Data.define(:date, :column, :value, :level)
    Month = Data.define(:date, :column)

    # Shares of the days separating the four levels of color.
    QUANTILES = [0.25, 0.5, 0.75].freeze
    LEVELS = (0..(QUANTILES.size + 1))

    # Columns needed by the name of a month.
    MONTH_WIDTH = 2

    # @param data [Hash{Date => Integer}] values of consecutive days
    def initialize(data)
      @data = data
    end

    def total
      @data.values.sum
    end

    def days
      @data.map do |date, value|
        Day.new(date: date, column: column(date), value: value, level: level(value))
      end
    end

    def weeks_count
      column(@data.keys.last)
    end

    # Months starting in the period, without the last one when its name would
    # overflow the chart.
    def months
      @data.keys
           .select { it.day == 1 }
           .map { Month.new(date: it, column: column(it)) }
           .reject { it.column > weeks_count - MONTH_WIDTH + 1 }
    end

    private

    def column(date)
      first_week = @data.keys.first.beginning_of_week

      ((date - first_week).to_i / 7) + 1
    end

    # The levels follow the distribution of the values rather than the highest
    # one: a single day with a massive import would make all the others pale.
    def level(value)
      return 0 if value.zero?

      1 + thresholds.count { value > it }
    end

    def thresholds
      @thresholds ||= begin
        values = @data.values.select(&:positive?).sort

        QUANTILES.map { values[(values.size * it).ceil - 1] }
      end
    end
  end
end
