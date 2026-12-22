require 'test_helper'

module OpeningHours
  class SlotsTest < ActiveSupport::TestCase
    # Minutes of the week at which each day starts.
    MONDAY = 0
    FRIDAY = 4 * 24 * 60
    SUNDAY = 6 * 24 * 60
    END_OF_WEEK = 7 * 24 * 60

    {
      'Mo-Fr 09:00-18:00' => [[540, 1080], [1980, 2520], [3420, 3960], [4860, 5400], [6300, 6840]],
      'Fr 22:00-02:00' => [[FRIDAY + 1320, FRIDAY + 1440 + 120]],
      'Su 22:00-02:00' => [[MONDAY, MONDAY + 120], [SUNDAY + 1320, END_OF_WEEK]],
      'Mo 10:00-24:00' => [[600, 1440]],
      'Mo,We 10:00-12:00,14:00-16:00' => [[600, 720], [840, 960], [3480, 3600], [3720, 3840]],
      'Mo-We 09:00-18:00; Tu off' => [[540, 1080], [3420, 3960]],
      'Mo 10:00-12:00,14:00+' => [[600, 720]],
      '24/7' => [[MONDAY, END_OF_WEEK]],
      'Sa "by appointment"' => [],
      '' => []
    }.each do |opening_hours, slots|
      test "should convert #{opening_hours.inspect} into slots of the week" do
        assert_equal slots, Slots.call(opening_hours)
      end
    end

    test 'should convert missing opening hours into no slot' do
      assert_equal [], Slots.call(nil)
    end

    # 2026-12-07 is a monday.
    {
      '2026-12-07 00:00' => 0,
      '2026-12-08 09:30' => 1440 + 570,
      '2026-12-13 23:59' => END_OF_WEEK - 1
    }.each do |time, minute|
      test "should give the minute of the week of #{time}" do
        assert_equal minute, Slots.minute_of_week(Time.find_zone!('UTC').parse(time))
      end
    end
  end
end
