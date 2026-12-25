require 'test_helper'

class SEOHelperTest < ActionView::TestCase
  test 'should share the same image on every social network' do
    assert_equal(
      { og: { image: 'https://example.com/bar.jpg' },
        twitter: { card: 'summary', image: 'https://example.com/bar.jpg' } },
      share_image_tags('https://example.com/bar.jpg', card: 'summary')
    )
  end

  test 'should give the URL of a page in each locale, the default one for the other languages' do
    urls = alternate_urls { |locale| "/#{locale}/map" }

    assert_equal [*I18n.available_locales, :'x-default'], urls.keys
    assert_equal '/fr/map', urls[:fr]
    assert_equal "/#{I18n.default_locale}/map", urls[:'x-default']
  end
end
