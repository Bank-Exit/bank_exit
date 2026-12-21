require 'test_helper'

class ArticlesHelperTest < ActionView::TestCase
  test 'should link to an article with its title in the current locale' do
    I18n.with_locale(:fr) do
      link = Nokogiri::HTML.fragment(article_link_to(Tutorial, 'monero-nokyc')).at_css('a')

      assert_equal Tutorial.find('monero-nokyc').title, link.text
      assert_equal tutorial_path('monero-nokyc'), link['href']
    end
  end

  test 'should raise an error for an unknown article' do
    assert_raises(ActiveRecord::RecordNotFound) do
      article_link_to(Blog, 'unknown')
    end
  end
end
