require 'test_helper'

module OpeningHours
  class CheckerTest < ActiveSupport::TestCase
    # 2026-12-07 is a monday.
    [
      ['Mo-Fr 10:00-12:00,14:00-18:00', '2026-12-07 10:00', 0],
      ['Mo-Fr 10:00-12:00,14:00-18:00', '2026-12-11 17:59', 0],
      # Single days
      ['Mo,We 10:00-18:00', '2026-12-09 11:00', 0],
      # Days over two weeks
      ['Sa-Mo 10:00-18:00', '2026-12-07 11:00', 0],
      ['Sa-Mo 10:00-18:00', '2026-12-13 11:00', 0],
      # Hours after midnight
      ['Fr 22:00-02:00', '2026-12-11 23:00', 0],
      ['Fr 22:00-02:00', '2026-12-12 01:59', 0],
      ['Su 22:00-26:00', '2026-12-07 01:00', 0],
      ['Mo 10:00-24:00', '2026-12-07 23:59', 0],
      # Several rules
      ['Mo-Fr 10:00-18:00; Sa 10:00-12:00', '2026-12-11 11:00', 0],
      ['Mo-Fr 10:00-18:00; Sa 10:00-12:00', '2026-12-12 11:00', 1],
      ['Fr 22:00-02:00; Sa 10:00-12:00', '2026-12-12 01:00', 0],
      # Overridden days
      ['Mo-Su 09:00-18:00; We 10:00-12:00', '2026-12-09 11:00', 1],
      ['Mo-Su 09:00-18:00; We off', '2026-12-10 11:00', 0],
      # Always open
      ['24/7', '2026-12-13 03:00', 0],
      # Public holidays closure before the opening rules
      ['PH off; Mo-Fr 09:00-18:00', '2026-12-07 11:00', 0],
      # Additional rules
      ['Mo-Fr 09:00-12:00, Sa 14:00-16:00', '2026-12-07 10:00', 0],
      ['Mo-Fr 09:00-12:00, Sa 14:00-16:00', '2026-12-12 15:00', 1],
      # Additional hours on a day
      ['Mo-Fr 09:00-12:00, We 14:00-16:00', '2026-12-09 10:00', 0],
      ['Mo-Fr 09:00-12:00, We 14:00-16:00', '2026-12-09 15:00', 1],
      ['We 09:00-19:00; Mo 10:00-12:00, We 14:00-18:00', '2026-12-09 11:00', 0],
      # Overridden additional rules
      ['Mo-Fr 09:00-18:00, We off', '2026-12-10 10:00', 0],
      # Comments and unsupported rules on other days
      ['Mo-Fr 09:00-12:00, Sa "by appointment"', '2026-12-07 10:00', 0],
      ['Mo-Fr 09:00-19:00; Sa "by appointment"', '2026-12-07 11:00', 0],
      ['Mo-Fr 09:00-19:00; Sa 10:00+ "on weekends"', '2026-12-07 11:00', 0],
      # Hours without a known end
      ['Mo-Fr 09:00-19:00; Sa,Su 10:00+', '2026-12-07 11:00', 0],
      ['Mo 10:00-12:00,14:00+', '2026-12-07 11:00', 0],
      ['Tu-Fr 11:00+; Sa 09:00+; Su 09:00-20:00; Mo 07:00-16:00; Tu-Su 07:00+', '2026-12-07 11:00', 3]
    ].each do |opening_hours, time, index|
      test "should find the open rule #{index} of #{opening_hours.inspect} on #{time}" do
        assert_equal index, Checker.open_rule_index(opening_hours, Time.zone.parse(time))
      end
    end

    [
      ['Mo-Fr 10:00-12:00,14:00-18:00', '2026-12-07 09:59'],
      ['Mo-Fr 10:00-12:00,14:00-18:00', '2026-12-07 12:00'],
      ['Mo-Fr 10:00-12:00,14:00-18:00', '2026-12-12 11:00'],
      # Single days
      ['Mo,We 10:00-18:00', '2026-12-08 11:00'],
      # Days over two weeks
      ['Sa-Mo 10:00-18:00', '2026-12-08 11:00'],
      # Hours after midnight
      ['Fr 22:00-02:00', '2026-12-12 02:00'],
      ['Fr 22:00-02:00', '2026-12-11 01:00'],
      ['Mo 10:00-24:00', '2026-12-08 00:00'],
      # Overridden days
      ['Mo-Su 09:00-18:00; We off', '2026-12-09 11:00'],
      # Additional rules
      ['Mo-Fr 09:00-12:00, Sa 14:00-16:00', '2026-12-12 10:00'],
      # Overridden additional rules
      ['Mo-Fr 09:00-12:00, We 14:00-16:00; We off', '2026-12-09 10:00'],
      ['Mo-Fr 09:00-18:00, We off', '2026-12-09 10:00'],
      # Comments
      ['Mo-Fr 09:00-12:00, Sa "by appointment"', '2026-12-12 10:00'],
      ['Mo-Fr 09:00-19:00; Sa "by appointment"', '2026-12-12 11:00'],
      ['Mo-Fr 09:00-19:00; Fr "by appointment"', '2026-12-11 11:00'],
      # Hours without a known end
      ['Mo-Fr 10:00+', '2026-12-07 11:00'],
      ['Mo 10:00-12:00,14:00+', '2026-12-07 15:00'],
      ['Su 09:00-20:00; Tu-Su 07:00+', '2026-12-13 11:00'],
      # Unsupported or missing values
      ['"by appointment"', '2026-12-07 11:00'],
      ['Mo-Fr 10:00-18:00; Dec off', '2026-12-07 11:00'],
      ['', '2026-12-07 11:00'],
      [nil, '2026-12-07 11:00']
    ].each do |opening_hours, time|
      test "should find no open rule of #{opening_hours.inspect} on #{time}" do
        assert_nil Checker.open_rule_index(opening_hours, Time.zone.parse(time))
      end
    end

    [
      ['Mo-Sa 10:00-18:00; Su off', '2026-12-13 11:00', 1],
      ['Mo-Sa 10:00-18:00; Su closed', '2026-12-13 11:00', 1],
      ['Su off; Mo-Sa 10:00-18:00', '2026-12-13 11:00', 0],
      # Overridden days
      ['Mo-Su 09:00-18:00; We off', '2026-12-09 11:00', 1],
      # Overridden additional rules
      ['Mo-Fr 09:00-18:00, We off', '2026-12-09 10:00', 1],
      # Closed after the hours of the day before
      ['Sa 22:00-02:00; Su off', '2026-12-13 02:00', 1]
    ].each do |opening_hours, time, index|
      test "should find the closed rule #{index} of #{opening_hours.inspect} on #{time}" do
        assert_equal index, Checker.closed_rule_index(opening_hours, Time.zone.parse(time))
      end
    end

    [
      # Open
      ['Mo-Sa 10:00-18:00; Su off', '2026-12-07 11:00'],
      ['24/7', '2026-12-13 03:00'],
      # Still open from the hours of the day before
      ['Sa 22:00-02:00; Su off', '2026-12-13 01:00'],
      # Not open at this time, but not explicitly closed
      ['Mo-Sa 10:00-18:00; Su off', '2026-12-07 09:00'],
      ['Mo-Fr 10:00-18:00', '2026-12-13 11:00'],
      ['Mo-Fr 09:00-12:00, Sa "by appointment"', '2026-12-12 10:00'],
      ['Mo-Fr 10:00+', '2026-12-07 11:00'],
      # Closed rule with additional hours on the same day
      ['Mo-Fr 09:00-18:00, We off, We 14:00-16:00', '2026-12-09 10:00'],
      # Unsupported or missing values
      ['Su off; Dec off', '2026-12-13 11:00'],
      ['', '2026-12-13 11:00'],
      [nil, '2026-12-13 11:00']
    ].each do |opening_hours, time|
      test "should find no closed rule of #{opening_hours.inspect} on #{time}" do
        assert_nil Checker.closed_rule_index(opening_hours, Time.zone.parse(time))
      end
    end
  end
end
