require 'test_helper'

module Charts
  class HeatmapTest < ActiveSupport::TestCase
    DATA = {
      ['France', '1 Jan'] => 1,
      ['France', '2 Jan'] => 4,
      ['Spain', '1 Jan'] => 0,
      ['Spain', '2 Jan'] => 2
    }.freeze

    test 'should be empty without data' do
      assert_predicate Heatmap.new({}), :empty?
      assert_not_predicate Heatmap.new(DATA), :empty?
    end

    test 'should list the columns' do
      assert_equal ['1 Jan', '2 Jan'], Heatmap.new(DATA).columns
    end

    test 'should rate each cell against the highest value' do
      expected = [['France', nil, [[1, 0.25], [4, 1.0]]], ['Spain', nil, [[0, 0.0], [2, 0.5]]]]

      assert_equal expected, rows(DATA)
    end

    test 'should keep the key of each row' do
      data = { ['France', '1 Jan', 'FR'] => 1, ['France', '2 Jan', 'FR'] => 2 }

      assert_equal [['France', 'FR', [[1, 0.5], [2, 1.0]]]], rows(data)
    end

    private

    def rows(data)
      Heatmap.new(data).rows.map { |row| [row.label, row.key, row.cells.map { [it.value, it.ratio] }] }
    end
  end
end
