require 'test_helper'

module Charts
  class SeriesTest < ActiveSupport::TestCase
    DATA = [['Bar', 1], ['Cafe', 4], ['Farm', 1]].freeze

    test 'should be empty without data' do
      assert_predicate Series.new([]), :empty?
      assert_not_predicate Series.new(DATA), :empty?
    end

    test 'should be zero with zeros only or without data' do
      assert_predicate Series.new([['Bar', 0], ['Cafe', 0]]), :zero?
      assert_predicate Series.new([]), :zero?
      assert_not_predicate Series.new(DATA), :zero?
    end

    {
      'the points' => [DATA, [['Bar', 1, 0.25, nil], ['Cafe', 4, 1.0, nil], ['Farm', 1, 0.25, nil]]],
      'the points with their key' => [[['Café', 4, 'cafe'], ['Ferme', 1, 'farm']],
                                      [['Café', 4, 1.0, 'cafe'], ['Ferme', 1, 0.25, 'farm']]],
      'the points of a hash' => [{ 'Bar' => 2 }, [['Bar', 2, 1.0, nil]]],
      'the points with zeros only' => [[['Bar', 0]], [['Bar', 0, 0.0, nil]]],
      'no points without data' => [[], []]
    }.each do |description, (data, points)|
      test "should rate #{description}" do
        assert_equal points, values(Series.new(data).points)
      end
    end

    test 'should rate the points against the highest value of another series' do
      expected = [['Bar', 1, 0.125, nil], ['Cafe', 4, 0.5, nil], ['Farm', 1, 0.125, nil]]

      assert_equal expected, values(Series.new(DATA, max: 8).points)
    end

    test 'should rank the points from the highest value' do
      assert_equal %w[Cafe Bar Farm], Series.new(DATA).ranked_points.map(&:label)
    end

    {
      3 => [%w[Cafe], %w[Bar Farm]],
      5 => [%w[Cafe Bar Farm], []],
      nil => [%w[Cafe Bar Farm], []]
    }.each do |minimum, labels|
      test "should collapse the points beyond the minimum of #{minimum.inspect}" do
        assert_equal(labels, Series.new(DATA).collapsible_points(minimum).map { |points| points.map(&:label) })
      end
    end

    {
      'a tick per point' => [DATA, [['Bar', 1], ['Cafe', 1], ['Farm', 1]]],
      'ticks over several points' => [(1..7).map { [it.to_s, it] }, [['1', 2], ['3', 2], ['5', 2], [nil, 1]]],
      'no tick without data' => [[], []]
    }.each do |description, (data, ticks)|
      test "should place #{description}" do
        assert_equal ticks, values(Series.new(data).ticks)
      end
    end

    private

    # @return [Array<Array>] the attribute values of each point or tick
    def values(items)
      items.map { it.to_h.values }
    end
  end
end
