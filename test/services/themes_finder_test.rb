require 'test_helper'

class ThemesFinderTest < ActiveSupport::TestCase
  test 'should find the regular themes' do
    assert_equal({ light: :bumblebee, dark: :'nord-night' }, ThemesFinder.call(Date.new(2025, 3, 1)))
  end

  test 'should be Christmas time when it is forced, whatever the snowflakes feature' do
    with_feature(:snowflakes, false) do
      assert_predicate ThemesFinder.new(Date.new(2026, 5, 1), christmas: true), :christmas_time?
    end
  end

  [Date.new(2025, 12, 1), Date.new(2025, 12, 25), Date.new(2026, 1, 8)].each do |date|
    test "should not be Christmas time on #{date} without the snowflakes feature" do
      with_feature(:snowflakes, false) do
        assert_not_predicate ThemesFinder.new(date), :christmas_time?
      end
    end
  end

  # Christmas time spans from December 10th to January 10th.
  [Date.new(2025, 12, 10), Date.new(2025, 12, 25), Date.new(2026, 1, 2), Date.new(2026, 1, 10)].each do |date|
    test "should be Christmas time on #{date} with the snowflakes feature" do
      with_feature(:snowflakes, true) do
        assert_predicate ThemesFinder.new(date), :christmas_time?
      end
    end
  end

  [Date.new(2025, 12, 1), Date.new(2025, 12, 9), Date.new(2026, 1, 11), Date.new(2026, 1, 20)].each do |date|
    test "should not be Christmas time on #{date} with the snowflakes feature" do
      with_feature(:snowflakes, true) do
        assert_not_predicate ThemesFinder.new(date), :christmas_time?
      end
    end
  end
end
