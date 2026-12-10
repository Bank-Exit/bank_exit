require 'test_helper'

module Charts
  class AreaTest < ActiveSupport::TestCase
    DATA = { 2000 => 5, 2002 => 8, 2010 => 10 }.freeze

    test 'should be empty without data' do
      assert_predicate Area.new({}), :empty?
      assert_not_predicate Area.new(DATA), :empty?
    end

    test 'should place the points from the bottom left to the top right' do
      expected = [[2000, 5, 0.0, 50.0], [2002, 8, 20.0, 20.0], [2010, 10, 100.0, 0.0]]

      assert_equal expected, points(DATA)
    end

    test 'should center a single point' do
      assert_equal [[2000, 5, 50.0, 0.0]], points({ 2000 => 5 })
    end

    test 'should draw the line of the points' do
      assert_equal '0.0,50.0 20.0,20.0 100.0,0.0', Area.new(DATA).line
    end

    test 'should close the polygon of the area at the bottom' do
      assert_equal '0.0,100 0.0,50.0 20.0,20.0 100.0,0.0 100.0,100', Area.new(DATA).polygon
    end

    private

    def points(data)
      Area.new(data).points.map { it.to_h.values }
    end
  end
end
