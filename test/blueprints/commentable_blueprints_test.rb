require 'test_helper'

# The `with_comments` view of the blueprints of the commentable records.
class CommentableBlueprintsTest < ActiveSupport::TestCase
  { DirectoryBlueprint => :directory, MerchantBlueprint => :merchant }.each do |blueprint, factory|
    test "should render no comments for a #{factory} without comments" do
      json = blueprint.render_as_hash(FactoryBot.create(factory), view: :with_comments)

      assert_empty json[:comments]
    end

    test "should render only the visible comments of the #{factory}" do
      record = FactoryBot.create(factory)
      FactoryBot.create(:comment, content: 'This is a test comment for validation.', rating: 2, language: 'en',
                                  commentable: record)
      FactoryBot.create(:comment, :flagged, commentable: record)
      FactoryBot.create(:comment)

      json = blueprint.render_as_hash(record, view: :with_comments)

      assert_equal [{ content: 'This is a test comment for validation.', language: 'en', rating: 2 }], json[:comments]
    end
  end
end
