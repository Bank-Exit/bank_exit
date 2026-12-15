require 'test_helper'

class CommentsHelperTest < ActionView::TestCase
  test 'should list the rating options from the best to the worst' do
    assert_equal [
      ['⭐⭐⭐⭐⭐ (5/5)', 5],
      ['⭐⭐⭐⭐ (4/5)', 4],
      ['⭐⭐⭐ (3/5)', 3],
      ['⭐⭐ (2/5)', 2],
      ['⭐ (1/5)', 1]
    ], comment_rating_select_input
  end
end
