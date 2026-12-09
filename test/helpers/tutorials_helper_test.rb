require 'test_helper'

class TutorialsHelperTest < ActionView::TestCase
  {
    beginner: 'badge-success',
    intermediate: 'badge-warning',
    expert: 'badge-error',
    not_handled: 'badge-neutral'
  }.each do |level, badge|
    test "should give the #{badge} class to the #{level} level" do
      assert_equal badge, tutorial_class_by_level(level)
    end
  end
end
