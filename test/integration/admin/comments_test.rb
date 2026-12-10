require 'test_helper'

module Admin
  class CommentsTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin admin moderator].freeze
    COMMENT_TRAITS = { 'a comment' => [], 'a flagged comment' => [:flagged] }.freeze

    test 'should warn that the comments are disabled' do
      sign_in_with_role(:admin)

      with_feature(:comments, false) { get '/en/admin/comments' }

      assert_select 'button[commandfor="comments_disabled_help"]'
    end

    ALLOWED_ROLES.each do |role|
      test "should list the comments to a #{role}" do
        FactoryBot.create_list(:comment, 3)
        FactoryBot.create(:comment, :flagged)
        sign_in_with_role(role)

        get '/admin/comments'

        assert_response :ok
      end

      test "should let a #{role} unflag a comment" do
        comment = FactoryBot.create(:comment, :flagged)
        sign_in_with_role(role)

        patch "/admin/comments/#{comment.id}"

        assert_nil comment.reload.flag_reason
        assert_redirected_to admin_comments_path
        assert_equal I18n.t('admin.comments.update.notice'), flash[:notice]
      end

      COMMENT_TRAITS.each do |description, traits|
        test "should let a #{role} delete #{description}" do
          comment = FactoryBot.create(:comment, *traits)
          sign_in_with_role(role)

          assert_difference(-> { Comment.count }, -1) { delete "/admin/comments/#{comment.id}" }

          assert_redirected_to admin_comments_path
          assert_equal I18n.t('admin.comments.destroy.notice'), flash[:notice]
        end
      end
    end

    test_access_restricted_to ALLOWED_ROLES, 'list the comments' do
      get '/admin/comments'
    end

    test_access_restricted_to ALLOWED_ROLES, 'unflag a comment' do
      patch "/admin/comments/#{FactoryBot.create(:comment, :flagged).id}"
    end

    test_access_restricted_to ALLOWED_ROLES, 'delete a comment' do
      delete "/admin/comments/#{FactoryBot.create(:comment).id}"
    end
  end
end
