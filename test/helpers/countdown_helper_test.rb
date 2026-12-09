require 'test_helper'

class CountdownHelperTest < ActionView::TestCase
  test 'should count nothing when the deadline is in the past' do
    travel_to Time.zone.local(2025, 5, 15, 12, 0, 0)

    assert_equal({ months: 0, days: 0, hours: 0, minutes: 0, seconds: 0 },
                 countdown_to(Time.zone.local(2025, 5, 10, 0, 0, 0)))
  end

  test 'should count the seconds before a close deadline' do
    travel_to Time.zone.local(2025, 5, 15, 12, 0, 0)

    assert_equal({ months: 0, days: 0, hours: 0, minutes: 1, seconds: 40 },
                 countdown_to(Time.zone.local(2025, 5, 15, 12, 1, 40)))
  end

  test 'should count the months before a deadline more than a month away' do
    travel_to Time.zone.local(2025, 5, 15, 12, 0, 0)

    countdown = countdown_to(Time.zone.local(2025, 7, 20, 14, 30, 0))

    assert_equal 2, countdown[:months]
    assert_operator 4, :<=, countdown[:days]
    assert_includes 0..23, countdown[:hours]
  end

  test 'should count from the end of a month' do
    travel_to Time.zone.local(2025, 1, 31, 0, 0, 0)

    countdown = countdown_to(Time.zone.local(2025, 3, 1, 0, 0, 0))

    assert_equal 1, countdown[:months]
    assert_includes 0..31, countdown[:days]
  end

  test 'should count February 29 in a leap year' do
    travel_to Time.zone.local(2024, 2, 28, 12, 0, 0)

    countdown = countdown_to(Time.zone.local(2024, 3, 1, 12, 0, 0))

    assert_equal 0, countdown[:months]
    assert_equal 2, countdown[:days]
  end
end
