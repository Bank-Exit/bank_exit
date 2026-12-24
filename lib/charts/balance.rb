module Charts
  # Gains above an axis and losses below it, by period, on the same scale.
  #
  # @example
  #   Charts::Balance.new([['Nov', 30, 10], ['Dec', 15, 0]])
  class Balance
    Column = Data.define(:label, :gain, :loss, :gain_ratio, :loss_ratio)

    # @param data [Array<Array(String, Integer, Integer)>] label, gain and loss
    def initialize(data)
      @data = data
    end

    # The ratios are relative to the height of the whole chart.
    def columns
      @data.map do |label, gain, loss|
        Column.new(label: label, gain: gain, loss: loss, gain_ratio: ratio(gain), loss_ratio: ratio(loss))
      end
    end

    # Share of the height which is above the axis.
    def gain_share
      ratio(max_gain)
    end

    def empty?
      height.zero?
    end

    private

    def max_gain
      @data.map(&:second).max.to_i
    end

    def height
      max_gain + @data.map(&:third).max.to_i
    end

    def ratio(value)
      height.zero? ? 0.0 : (value / height.to_f).round(4)
    end
  end
end
