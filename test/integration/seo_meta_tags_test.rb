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

  test 'should describe a merchant without description from its data' do
    merchant = FactoryBot.create(:merchant, :monero, :lightning, :lightning_contactless, name: 'Foo')

    {
      en: 'Foo accepts payments in Monero and Bitcoin Lightning. Bakery, MyCity, France',
      fr: 'Foo accepte les paiements en Monero et Bitcoin Lightning. Boulangerie, MyCity, France'
    }.each do |locale, description|
      get public_send("merchant_#{locale}_path", merchant)

      assert_equal description, css_select('meta[name="description"]').sole['content']
    end
  end

  test 'should skip the missing location in the description of a merchant' do
    {
      { city: nil } => 'Foo accepts payments in Monero. Bakery, France',
      { city: '' } => 'Foo accepts payments in Monero. Bakery, France',
      { city: nil, country: nil } => 'Foo accepts payments in Monero. Bakery',
      { city: nil, country: nil, category: nil } => 'Foo accepts payments in Monero.'
    }.each do |attributes, description|
      merchant = FactoryBot.create(:merchant, :monero, name: 'Foo', **attributes)

      get merchant_en_path(merchant)

      assert_equal description, css_select('meta[name="description"]').sole['content']
    end
  end

  test 'should add the description of a merchant after its data' do
    merchant = FactoryBot.create(:merchant, :monero, name: 'Foo', description: "Fresh bread\nevery day")

    get merchant_en_path(merchant)

    assert_equal 'Foo accepts payments in Monero. Bakery, MyCity, France. Fresh bread every day',
                 css_select('meta[name="description"]').sole['content']
  end

  test 'should not index the search results and the embedded map' do
    ['/en/search', '/en/search?query=foo', '/en/map/embed'].each do |path|
      get path

      assert_response :ok
      assert_equal 'noindex', css_select('meta[name="robots"]').sole['content']
    end
  end

  test 'should index the other pages' do
    ['/en', '/en/map', '/en/directories'].each do |path|
      get path

      assert_response :ok
      assert_select 'meta[name="robots"]', count: 0
    end
  end

  test 'should stay on the French page and declare the English one as x-default' do
    {
      '/fr' => :root_en_url,
      '/fr/map/8/10/10' => :maps_en_url,
      '/fr/directories' => :directories_en_url
    }.each do |french_path, english_route|
      get french_path

      assert_response :ok
      assert_select 'html[lang="fr"]'
      assert_equal public_send(english_route), css_select('head link[rel="alternate"][hreflang="x-default"]').sole['href']
    end
  end

  test 'should only declare the available translations of an article' do
    # Neither its title nor its text is translated in German.
    get '/de/blogs/cbdc-digital-euro'

    assert_equal blog_en_url('cbdc-digital-euro'), css_select('link[rel="canonical"]').sole['href']
    assert_equal %w[en es fr x-default], css_select('head link[rel="alternate"][hreflang]').pluck('hreflang').sort

    # Only its title is translated in German.
    get '/de/projects/cheque'

    assert_equal project_en_url('cheque'), css_select('link[rel="canonical"]').sole['href']
    assert_equal %w[en fr x-default], css_select('head link[rel="alternate"][hreflang]').pluck('hreflang').sort
  end

  test 'should keep a translated article as canonical' do
    get '/es/blogs/cbdc-digital-euro'

    assert_equal blog_es_url('cbdc-digital-euro'), css_select('link[rel="canonical"]').sole['href']
  end
end
