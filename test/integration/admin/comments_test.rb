require 'test_helper'

module Admin
  class CommentsTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin admin moderator].freeze
    COMMENT_TRAITS = { 'a comment' => [], 'a flagged comment' => [:flagged] }.freeze

    test 'should not open the comments when they are disabled' do
      sign_in_with_role(:admin)

      with_feature(:comments, false) { get '/en/admin/comments' }

      assert_access_denied
    end

    test 'should link the flagged comments to the whole list' do
      FactoryBot.create(:comment, :flagged)
      sign_in_with_role(:admin)

      get '/en/admin/comments', params: { show_flagged: true }

      assert_select 'nav.tabs a[aria-current="page"][href$="show_flagged=true"]', count: 1
      assert_select 'nav.tabs a[href$="/admin/comments"]', count: 1
    end

    test 'should link the comment of a directory to its form' do
      directory = FactoryBot.create(:directory)
      FactoryBot.create(:comment, commentable: directory)
      sign_in_with_role(:super_admin)

      get '/en/admin/comments'

      assert_select "tbody a[href='/en/admin/directory/#{directory.to_param}/edit']", count: 1
    end

    test 'should list the comments by recency' do
      FactoryBot.create(:comment, content: 'Older comment', created_at: 2.days.ago)
      FactoryBot.create(:comment, content: 'Recent comment', created_at: 1.day.ago)
      sign_in_with_role(:admin)

      get '/en/admin/comments'

      contents = css_select('tbody .chat-bubble').map { it.text.squish }

      assert_equal ['Recent comment', 'Older comment'], contents
    end

    test 'should filter the comments by rating in both tabs' do
      FactoryBot.create(:comment, rating: 2)
      FactoryBot.create(:comment, :flagged, rating: 2)
      FactoryBot.create(:comment, :flagged, rating: 5)
      sign_in_with_role(:admin)

      get '/en/admin/comments', params: { rating: 2 }

      assert_select 'tbody tr', count: 2
      assert_select 'select[name="rating"] option[selected][value="2"]', count: 1
      assert_select '.tab[href="/en/admin/comments?rating=2"]', text: /All comments\s+2/
      assert_select '.tab[href="/en/admin/comments?rating=2&show_flagged=true"]', text: /Reported comments\s+1/
    end

    test 'should update the list when the rating changes' do
      FactoryBot.create(:comment, rating: 2)
      sign_in_with_role(:admin)

      get '/en/admin/comments', params: { rating: 5 }, as: :turbo_stream

      assert_select 'turbo-stream[target="comments"]', text: /There is no comment to display/
      assert_select 'turbo-stream[target="comments_count"]'
      assert_select 'turbo-stream[target="comments_tabs"]'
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

    test 'should not report success when unflagging fails' do
      comment = FactoryBot.create(:comment, :flagged)
      comment.update_column(:content, '')
      sign_in_with_role(:admin)

      patch "/admin/comments/#{comment.id}"

      assert_equal 'spam', comment.reload.flag_reason
      assert_redirected_to admin_comments_path
      assert_nil flash[:notice]
      assert_predicate flash[:alert], :present?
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
