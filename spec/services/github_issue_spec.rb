require 'rails_helper'

RSpec.describe GithubIssue do
  let(:issue_class) do
    Class.new(described_class) do
      def initialize(text)
        @text = text
      end

      private

      def title = 'Title'
      def body = quote(@text)
      def labels = %w[anomaly]
    end
  end

  before do
    stub_request(:post, /api.github.com/)
      .with(body: {
        title: 'Title',
        body: "> first line\n> second line",
        labels: ['anomaly', I18n.t(I18n.locale, scope: 'languages', locale: :en)]
      }.to_json)
  end

  it 'quotes every line and adds the language label' do
    expect(issue_class.call("first line\r\nsecond line")).to be_success
  end

  context 'when a subclass does not implement #title' do
    let(:issue_class) { Class.new(described_class) }

    it { expect { issue_class.call }.to raise_error(NotImplementedError) }
  end
end
