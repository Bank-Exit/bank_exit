require 'test_helper'

module Comments
  class ReportsTest < ActionDispatch::IntegrationTest
    VALID_REPORT = { flag_reason: :spam, description: 'Foobar' }.freeze

    test 'should display the report form of a comment of a merchant identified by its param' do
      merchant = FactoryBot.create(:merchant)
      comment = FactoryBot.create(:comment, commentable: merchant)

      get "/en/merchants/#{merchant.to_param}/comments/#{comment.id}/report/new", as: :turbo_stream

      assert_response :ok
    end

    test 'should redirect the HTML report form of a comment to its merchant' do
      merchant = FactoryBot.create(:merchant)
      comment = FactoryBot.create(:comment, commentable: merchant)

      get "/en/merchants/#{merchant.to_param}/comments/#{comment.id}/report/new"

      assert_redirected_to "/en/merchants/#{merchant.to_param}"
    end

    test 'should not find a merchant whose identifier is only in the slug' do
      merchant = FactoryBot.create(:merchant)
      comment = FactoryBot.create(:comment, commentable: merchant)

      get "/en/merchants/unknown-#{merchant.identifier}/comments/#{comment.id}/report/new", as: :turbo_stream

      assert_response :not_found
    end

    test 'should not find the report form of an unknown comment' do
      merchant = FactoryBot.create(:merchant)

      get "/en/merchants/#{merchant.to_param}/comments/unknown/report/new", as: :turbo_stream

      assert_response :not_found
    end

    test 'should label the fields of the report form' do
      merchant = FactoryBot.create(:merchant)
      comment = FactoryBot.create(:comment, commentable: merchant)

      get "/en/merchants/#{merchant.identifier}/comments/#{comment.id}/report/new", as: :turbo_stream

      form = Nokogiri::HTML5.fragment(response.body)

      assert_includes form.at_css('label[for="comment_report_flag_reason"]').text, 'Reason for the report'
      assert_includes form.at_css('label[for="comment_report_description"]').text, 'Description'
    end

    {
      merchant: ->(merchant) { "/merchants/#{merchant.identifier}" },
      directory: ->(directory) { "/directory/#{directory.id}" }
    }.each do |factory, commentable_path|
      test "should report a comment of a #{factory} by email" do
        comment = FactoryBot.create(:comment, commentable: FactoryBot.create(factory))
        path = "/en#{commentable_path.call(comment.commentable)}/comments/#{comment.id}/report"

        assert_enqueued_mail(CommentMailer, :send_report_comment) { post_report(path, VALID_REPORT) }

        assert_response :ok
        assert_equal 'spam', comment.reload.flag_reason
        assert_equal I18n.t('comments.reports.create.notice', locale: :en), flash[:notice]
      end

      test "should require a description to report a comment of a #{factory}" do
        comment = FactoryBot.create(:comment, commentable: FactoryBot.create(factory))
        path = "/en#{commentable_path.call(comment.commentable)}/comments/#{comment.id}/report"

        assert_no_enqueued_mail(CommentMailer, :send_report_comment) do
          post_report(path, { **VALID_REPORT, description: '' })
        end

        assert_response :unprocessable_content
        assert_nil flash[:alert]
      end

      test "should pretend to report a comment of a #{factory} when the captcha is filled" do
        comment = FactoryBot.create(:comment, commentable: FactoryBot.create(factory))
        path = "/en#{commentable_path.call(comment.commentable)}/comments/#{comment.id}/report"

        assert_no_enqueued_mail(CommentMailer, :send_report_comment) do
          post_report(path, { **VALID_REPORT, nickname: 'bot' })
        end

        assert_response :ok
        assert_equal I18n.t('comments.reports.create.notice', locale: :en), flash[:notice]
      end
    end

    test 'should not send the report email when the comment cannot be flagged' do
      comment = FactoryBot.create(:comment)
      comment.update_column(:content, '')
      path = "/en/merchants/#{comment.commentable.identifier}/comments/#{comment.id}/report"

      assert_no_enqueued_mail(CommentMailer, :send_report_comment) do
        post_report(path, VALID_REPORT)
      end

      assert_response :unprocessable_content
      assert_nil comment.reload.flag_reason
      assert_nil flash[:notice]
    end

    private

    def post_report(path, report)
      post path, params: { comment_report: report }, as: :turbo_stream
    end
  end
end
