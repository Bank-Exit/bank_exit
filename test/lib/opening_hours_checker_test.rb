require 'test_helper'

class OpeningHoursCheckerTest < ActiveSupport::TestCase
  # 2026-12-07 is a monday.
  [
    ['Mo-Fr 09:00-12:00, Sa 14:00-16:00', '2026-12-07 10:00', 0],
    ['Mo-Fr 09:00-12:00, Sa 14:00-16:00', '2026-12-12 15:00', 1],
    ['Mo-Fr 09:00-12:00, Sa 14:00-16:00', '2026-12-12 10:00', nil],
    # Additional hours on a day
    ['Mo-Fr 09:00-12:00, We 14:00-16:00', '2026-12-09 10:00', 0],
    ['Mo-Fr 09:00-12:00, We 14:00-16:00', '2026-12-09 15:00', 1],
    ['We 09:00-19:00; Mo 10:00-12:00, We 14:00-18:00', '2026-12-09 11:00', 0],
    # Overridden additional rules
    ['Mo-Fr 09:00-12:00, We 14:00-16:00; We off', '2026-12-09 10:00', nil],
    ['Mo-Fr 09:00-18:00, We off', '2026-12-09 10:00', nil],
    ['Mo-Fr 09:00-18:00, We off', '2026-12-10 10:00', 0],
    # Comments
    ['Mo-Fr 09:00-12:00, Sa "by appointment"', '2026-12-07 10:00', 0],
    ['Mo-Fr 09:00-12:00, Sa "by appointment"', '2026-12-12 10:00', nil]
  ].each do |opening_hours, time, expected|
    test "should return #{expected.inspect} for #{opening_hours.inspect} on #{time}" do
      index = OpeningHoursChecker.open_rule_index(opening_hours, Time.zone.parse(time))

      if expected.nil?
        assert_nil index
      else
        assert_equal expected, index
      end
    end
  end
end
