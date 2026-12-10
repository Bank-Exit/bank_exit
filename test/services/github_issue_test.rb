require 'test_helper'

class GithubIssueTest < ActiveSupport::TestCase
  class QuotingIssue < GithubIssue
    def initialize(text)
      @text = text
    end

    private

    def title = 'Title'
    def body = quote(@text)
    def labels = %w[anomaly]
  end

  class UntitledIssue < GithubIssue; end

  test 'should quote every line and add the language label' do
    issue = stub_request(:post, /api.github.com/).with(
      body: {
        title: 'Title',
        body: "> first line\n> second line",
        labels: ['anomaly', I18n.t(I18n.locale, scope: 'languages', locale: :en)]
      }.to_json
    )

    assert_predicate QuotingIssue.call("first line\r\nsecond line"), :success?
    assert_requested issue
  end

  test 'should require the subclasses to implement the title' do
    assert_raises(NotImplementedError) { UntitledIssue.call }
  end
end
