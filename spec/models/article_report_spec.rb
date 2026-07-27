require 'rails_helper'

RSpec.describe ArticleReport do
  subject(:article_report) do
    described_class.new(article: article, title: 'Foo', description: 'Bar')
  end

  let(:article) { Tutorial.find('session-messaging') }

  it { is_expected.to be_valid }

  context 'without article' do
    let(:article) { nil }

    it { is_expected.not_to be_valid }
  end

  context 'when the captcha is filled' do
    before { article_report.nickname = 'bot' }

    it { is_expected.not_to be_valid }
  end
end
