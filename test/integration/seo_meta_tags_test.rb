require 'test_helper'

class SEOMetaTagsTest < ActionDispatch::IntegrationTest
  {
    '' => 'welcome.index.title',
    '/directories' => 'directories.index.title',
    '/search' => 'searches.show.title'
  }.each do |path, key|
    test "should have its own title on /:locale#{path}" do
      I18n.available_locales.each do |locale|
        get "/#{locale}#{path}"

        title = I18n.t(key, locale: locale, fallback: false, raise: true)
        site = I18n.t('seo.default.title', locale: locale)

        assert_response :ok
        assert_equal "#{title} | #{site}", css_select('head title').sole.text.squish
        assert_select 'meta[property="og:title"]' do |tags|
          assert_equal [title], tags.pluck('content')
        end
      end
    end
  end

  { '' => 'welcome.index', '/directories' => 'directories.index' }.each do |path, scope|
    test "should have its own description on /:locale#{path}" do
      I18n.available_locales.each do |locale|
        get "/#{locale}#{path}"

        description = I18n.t('description', scope: scope, locale: locale, fallback: false, raise: true)

        assert_equal description, css_select('meta[name="description"]').sole['content']
      end
    end
  end

  test 'should have absolute links in the structured data of the FAQ' do
    I18n.available_locales.each do |locale|
      get "/#{locale}/faq"

      faq_page = css_select('script[type="application/ld+json"]')
                 .map { JSON.parse(it.text) }
                 .find { it['@type'] == 'FAQPage' }
      answers = faq_page['mainEntity'].map { it.dig('acceptedAnswer', 'text') }.join

      assert_not_includes answers, '{{'
      assert_includes answers, %(href="#{public_send("new_merchant_proposal_#{locale}_url")}")
    end
  end
end
