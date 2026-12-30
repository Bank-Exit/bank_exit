require 'test_helper'

class CommentTest < ActiveSupport::TestCase
  test 'should order comments by recency only on demand' do
    oldest = FactoryBot.create(:comment, created_at: 2.days.ago)
    newest = FactoryBot.create(:comment, created_at: 1.day.ago)

    assert_empty Comment.all.order_values
    assert_empty oldest.commentable.available_comments.order_values
    assert_equal [newest, oldest], Comment.by_recency.to_a
  end

  test 'should reject an invalid flag reason through the enum setter' do
    assert_raises(ArgumentError) { Comment.new(flag_reason: 'invalid') }
  end
end
