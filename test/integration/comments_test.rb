require 'test_helper'

class CommentsTest < ActionDispatch::IntegrationTest
  VALID_COMMENT = { content: 'Foobar', rating: 4, affidavit: '1' }.freeze

  { merchant: 1, directory: 0 }.each do |factory, count|
    test "should link the comments of a #{factory} to #{count} report form" do
      commentable = FactoryBot.create(factory)

      get public_send("#{factory}_comments_en_path", commentable)

      assert_select '#empty_comments'
      assert_select 'a[href$="/report/new"]', count: count
    end
  end

  {
    merchant: ->(merchant) { "/merchants/#{merchant.identifier}" },
    directory: ->(directory) { "/directory/#{directory.id}" }
  }.each do |factory, commentable_path|
    test "should redirect the comments of a #{factory} without locale" do
      get "#{commentable_path.call(FactoryBot.create(factory))}/comments"

      assert_response :redirect
    end

    test "should replace the comments of a #{factory} as a Turbo Stream" do
      commentable = FactoryBot.create(factory)
      FactoryBot.create(:comment, commentable: commentable)

      get "/en#{commentable_path.call(commentable)}/comments", as: :turbo_stream

      assert_select 'turbo-stream[action="replace"][target="comments"]'
    end

    test "should list the comments of a #{factory} by recency" do
      commentable = FactoryBot.create(factory)
      FactoryBot.create(:comment, commentable: commentable, content: 'Older comment', created_at: 2.days.ago)
      FactoryBot.create(:comment, commentable: commentable, content: 'Recent comment', created_at: 1.day.ago)

      get "/en#{commentable_path.call(commentable)}/comments"

      contents = css_select('.chat-bubble').map { it.text.squish }

      assert_equal ['Recent comment', 'Older comment'], contents
    end

    test "should redirect the comment form of a #{factory} without locale" do
      get "#{commentable_path.call(FactoryBot.create(factory))}/comments/new", as: :turbo_stream

      assert_response :redirect
    end

    test "should redirect the HTML comment form of a #{factory} to the #{factory}" do
      commentable = FactoryBot.create(factory)

      get "/en#{commentable_path.call(commentable)}/comments/new"

      assert_redirected_to public_send("#{factory}_en_path", commentable)
    end

    test "should comment a #{factory}" do
      path = "/en#{commentable_path.call(FactoryBot.create(factory))}/comments"

      assert_difference(-> { Comment.count }, 1) { post_comment(path, VALID_COMMENT) }

      assert_response :ok
      assert_equal I18n.t('comments.create.notice', locale: :en), flash[:notice]
    end

    # Any value of the checkbox means that it is checked.
    test "should comment a #{factory} with any value of the affidavit" do
      path = "/en#{commentable_path.call(FactoryBot.create(factory))}/comments"

      assert_difference(-> { Comment.count }, 1) { post_comment(path, { **VALID_COMMENT, affidavit: 'fake' }) }

      assert_response :ok
    end

    {
      'without the affidavit' => VALID_COMMENT.except(:affidavit),
      'without content' => { content: '', affidavit: '1' },
      'with a rating of 0' => { **VALID_COMMENT, rating: 0 },
      'with a content which is too long' => { **VALID_COMMENT, content: 'a' * (Comment::CONTENT_MAX_LENGTH + 1) },
      'with a pseudonym which is too long' => { **VALID_COMMENT, pseudonym: 'a' * (Comment::PSEUDONYM_MAX_LENGTH + 1) }
    }.each do |description, comment|
      test "should not comment a #{factory} #{description}" do
        path = "/en#{commentable_path.call(FactoryBot.create(factory))}/comments"

        assert_no_difference(-> { Comment.count }) { post_comment(path, comment) }

        assert_response :unprocessable_content
      end
    end

    test "should pretend to comment a #{factory} when the captcha is filled" do
      path = "/en#{commentable_path.call(FactoryBot.create(factory))}/comments"

      assert_no_difference(-> { Comment.count }) { post_comment(path, { **VALID_COMMENT, nickname: 'bot' }) }

      assert_response :ok
      assert_equal I18n.t('comments.create.notice', locale: :en), flash[:notice]
    end
  end

  test 'should comment the merchant of the identifier, not of a number in its slug' do
    # Created first, so that an `IN (...)` lookup would return it.
    other_merchant = FactoryBot.create(:merchant, identifier: '1990')
    merchant = FactoryBot.create(:merchant, identifier: '58062559', name: 'Bakery 1990')

    post_comment("/en/merchants/#{merchant.to_param}/comments", VALID_COMMENT)

    assert_equal 1, merchant.comments.count
    assert_equal 0, other_merchant.comments.count
  end

  test 'should neither list nor add the comments of a deleted merchant' do
    merchant = FactoryBot.create(:merchant, :deleted)
    path = "/en/merchants/#{merchant.identifier}/comments"

    get path

    assert_response :not_found

    assert_no_difference(-> { Comment.count }) { post_comment(path, VALID_COMMENT) }

    assert_response :not_found
  end

  test 'should neither list nor add the comments of a disabled directory' do
    path = "/en/directory/#{FactoryBot.create(:directory, enabled: false).id}/comments"

    get path

    assert_response :not_found

    assert_no_difference(-> { Comment.count }) { post_comment(path, VALID_COMMENT) }

    assert_response :not_found
  end

  test 'should not comment an unknown merchant' do
    post_comment('/en/merchants/unknown/comments', VALID_COMMENT)

    assert_response :not_found
  end

  private

  def post_comment(path, comment)
    post path, params: { comment: comment }, as: :turbo_stream
  end
end
