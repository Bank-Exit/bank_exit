require 'test_helper'

module Charts
  class CalendarTest < ActiveSupport::TestCase
    test 'should place the months in the column of their first day' do
      # From a Thursday to a Wednesday.
      calendar = calendar_between('2026-01-29', '2026-03-18')

      assert_equal 8, calendar.weeks_count
      assert_equal([[Date.new(2026, 2, 1), 1], [Date.new(2026, 3, 1), 5]],
                   calendar.months.map { [it.date, it.column] })
    end

    test 'should not name a month starting in the last week' do
      calendar = calendar_between('2026-01-29', '2026-03-01')

      assert_equal [Date.new(2026, 2, 1)], calendar.months.map(&:date)
    end

    test 'should spread the days between the levels whatever the highest value' do
      calendar = Calendar.new(values_from('2026-01-01', [0, 1, 2, 3, 5000]))

      assert_equal [0, 1, 2, 3, 4], calendar.days.map(&:level)
      assert_equal 5006, calendar.total
    end

    test 'should have only empty days without any value' do
      calendar = Calendar.new(values_from('2026-01-01', [0, 0]))

      assert_equal [0, 0], calendar.days.map(&:level)
    end

    private

    def calendar_between(first, last)
      Calendar.new((Date.parse(first)..Date.parse(last)).index_with(0))
    end

    def values_from(first, values)
      values.each_with_index.to_h { |value, index| [Date.parse(first) + index, value] }
    end
  end
end
