require 'test_helper'

# The `with_comments` view of the blueprints of the commentable records.
class CommentableBlueprintsTest < ActiveSupport::TestCase
  { DirectoryBlueprint => :directory, MerchantBlueprint => :merchant }.each do |blueprint, factory|
    test "should render no comments for a #{factory} without comments" do
      json = blueprint.render_as_hash(FactoryBot.create(factory), view: :with_comments)

      assert_empty json[:comments]
    end

    test "should render only the visible comments of the #{factory}, by recency" do
      record = FactoryBot.create(factory)
      FactoryBot.create(:comment, content: 'Older comment', rating: 2, language: 'en',
                                  created_at: 2.days.ago, commentable: record)
      FactoryBot.create(:comment, content: 'Recent comment', rating: 4, language: 'en',
                                  created_at: 1.day.ago, commentable: record)
      FactoryBot.create(:comment, :flagged, commentable: record)
      FactoryBot.create(:comment)

      json = blueprint.render_as_hash(record, view: :with_comments)

      expected = [
        { content: 'Recent comment', language: 'en', rating: 4 },
        { content: 'Older comment', language: 'en', rating: 2 }
      ]

      assert_equal expected, json[:comments]
    end
  end
end
