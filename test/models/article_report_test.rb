require 'test_helper'

class ArticleReportTest < ActiveSupport::TestCase
  test 'should be valid with an article, a title and a description' do
    assert_predicate article_report, :valid?
  end

  test 'should require an article' do
    assert_not_predicate article_report(article: nil), :valid?
  end

  test 'should be invalid when the captcha is filled' do
    assert_not_predicate article_report(nickname: 'bot'), :valid?
  end

  private

  def article_report(**attributes)
    ArticleReport.new(article: Tutorial.find('session-messaging'), title: 'Foo', description: 'Bar', **attributes)
  end
end
