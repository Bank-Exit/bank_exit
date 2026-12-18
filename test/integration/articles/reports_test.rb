require 'test_helper'

module Articles
  class ReportsTest < ActionDispatch::IntegrationTest
    VALID_REPORT = { title: 'Foo Bar Baz', description: 'Foobar' }.freeze

    {
      tutorials: ['session-messaging', 'Communicate privately with Session', 'tutorial'],
      blogs: ['nostr-protocol', 'Discover Nostr: A new protocol for sharing information on the Internet', 'blog'],
      projects: %w[map Map project]
    }.each do |resource, (identifier, title, type)|
      path = "/en/#{resource}/#{identifier}"

      test "should post the report form of a #{type} to its report path" do
        get "#{path}/report/new", as: :turbo_stream

        assert_response :ok
        assert_includes response.body, %(action="#{path}/report")
      end

      test "should not find the report form of an unknown #{type}" do
        get "/en/#{resource}/fakeID/report/new", as: :turbo_stream

        assert_response :not_found
      end

      test "should redirect the HTML report form of a #{type} to the #{type}" do
        get "#{path}/report/new"

        assert_redirected_to path
      end

      test "should report a #{type} on GitHub" do
        stub_request(:post, /api.github.com/).with(body: github_issue(resource, identifier, title, type).to_json)

        post_report("#{path}/report", VALID_REPORT)

        assert_response :ok
        assert_equal I18n.t('articles.reports.create.notice', locale: :en), flash[:notice]
      end

      test "should link the report of a #{type} sent from another locale to the English #{type}" do
        stub_request(:post, /api.github.com/)

        post_report("/fr/#{resource}/#{identifier}/report", VALID_REPORT)

        assert_requested(:post, /api.github.com/) do |request|
          issue = JSON.parse(request.body)

          issue['body'].include?("http://example.test#{path}\n") && issue['labels'].include?('french')
        end
      end

      test "should not report a #{type} when GitHub fails" do
        stub_request(:post, /api.github.com/).to_return_json(body: { message: 'Foobar error' }, status: 422)

        post_report("#{path}/report", VALID_REPORT)

        assert_response :unprocessable_content
        assert_equal 'Github API error: Foobar error', flash[:alert]
      end

      {
        'without title' => { **VALID_REPORT, title: '' },
        'without description' => { **VALID_REPORT, description: '' }
      }.each do |description, report|
        test "should not report a #{type} #{description}" do
          stub_request(:post, /api.github.com/)

          post_report("#{path}/report", report)

          assert_response :unprocessable_content
        end
      end

      test "should pretend to report a #{type} when the captcha is filled" do
        stub_request(:post, /api.github.com/)

        post_report("#{path}/report", { **VALID_REPORT, nickname: 'bot' })

        assert_response :ok
        assert_equal I18n.t('articles.reports.create.notice', locale: :en), flash[:notice]
        assert_not_requested :post, /api.github.com/
      end
    end

    private

    def post_report(path, report)
      post path, params: { article_report: report }, as: :turbo_stream
    end

    def github_issue(resource, identifier, title, type)
      {
        title: 'Foo Bar Baz',
        body: <<~MARKDOWN,
          An anomaly has been identified on the **#{title}** #{type}. Please take a look and fix content accordingly:

          > Foobar

          ---

          - #{type.capitalize}: http://example.test/en/#{resource}/#{identifier}

          *Note: this issue has been automatically opened from bank-exit website using the Github API.*
        MARKDOWN
        labels: [type, 'anomaly', 'english']
      }
    end
  end
end
