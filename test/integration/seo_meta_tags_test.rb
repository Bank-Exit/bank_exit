require 'test_helper'

class SEOMetaTagsTest < ActionDispatch::IntegrationTest
  {
    '' => 'welcome.index.title',
    '/directory' => 'directories.index.title',
    '/glossary' => 'glossaries.show.title',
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

  {
    '' => 'welcome.index',
    '/directory' => 'directories.index',
    '/glossary' => 'glossaries.show'
  }.each do |path, scope|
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

  test 'should set the canonical and social URLs of a merchant' do
    merchant = FactoryBot.create(
      :merchant, identifier: '123', original_identifier: 'way/123', name: 'Way Shop'
    )
    canonical = merchant_en_url(merchant, host: 'www.example.com')

    get merchant_en_path(merchant)

    assert_equal canonical, css_select('link[rel="canonical"]').sole['href']
    assert_equal merchant_fr_url(merchant, host: 'www.example.com'),
                 css_select('head link[rel="alternate"][hreflang="fr"]').sole['href']
    assert_equal canonical,
                 css_select('head link[rel="alternate"][hreflang="x-default"]').sole['href']
    assert_equal canonical, css_select('meta[property="og:url"]').sole['content']
    assert_equal canonical, css_select('meta[name="twitter:url"]').sole['content']
  end

  test 'should share the pages without image with the localized PWA screenshot' do
    merchant = FactoryBot.create(:merchant, :monero)
    # The translations do not fall back to English in the test environment.
    names = I18n.available_locales.to_h { |locale| [:"name_#{locale}", 'Foo'] }
    directory = FactoryBot.create(:directory, **names)

    I18n.available_locales.each do |locale|
      [
        "/#{locale}",
        public_send("faq_#{locale}_path"),
        public_send("merchant_#{locale}_path", merchant),
        public_send("directory_#{locale}_path", directory)
      ].each do |path|
        get path

        assert_response :ok
        assert_share_image "/pwa/screenshot-wide-#{locale}.jpg", card: 'summary_large_image'
        assert_select 'meta[property="og:image:width"][content="1920"]'
      end
    end
  end

  test 'should share the articles with their own image' do
    {
      '/en/blogs/nostr-protocol' => ['blogs/nostr-protocol/banner.jpg', 'summary_large_image'],
      '/en/tutorials/monero-nokyc' => ['tutorials/monero-nokyc/banner.jpg', 'summary_large_image'],
      '/en/projects/flyer' => ['projects/flyer/banner.jpg', 'summary_large_image']
    }.each do |path, (image, card)|
      get path

      assert_share_image ActionController::Base.helpers.image_path(image), card: card
      assert_select 'meta[property="og:type"][content="article"]'
      assert_select 'meta[property="og:image:width"]', count: 0
    end
  end

  test 'should share the blog, projects and tutorials pages with the collage of their banners' do
    {
      '/en/blogs' => 'blogs/collage.jpg',
      '/en/projects' => 'projects/collage.jpg',
      '/en/tutorials' => 'tutorials/collage.jpg'
    }.each do |path, image|
      get path

      assert_share_image ActionController::Base.helpers.image_path(image), card: 'summary_large_image'
      assert_select 'meta[property="og:image:width"]', count: 0
    end
  end

  test 'should share the merchants and directories with their banner' do
    [
      FactoryBot.create(:merchant, :monero, :with_banner),
      FactoryBot.create(:directory, :with_banner)
    ].each do |record|
      get polymorphic_path([record], locale: 'en')

      assert_share_image rails_blob_path(record.banner), card: 'summary_large_image'
    end
  end

  test 'should not index the search results and the embedded map' do
    ['/en/search', '/en/search?query=foo', '/en/map/embed'].each do |path|
      get path

      assert_response :ok
      assert_equal 'noindex', css_select('meta[name="robots"]').sole['content']
    end
  end

  test 'should index the other pages' do
    ['/en', '/en/map', '/en/directory'].each do |path|
      get path

      assert_response :ok
      assert_select 'meta[name="robots"]', count: 0
    end
  end

  test 'should stay on the French page and declare the English one as x-default' do
    {
      '/fr' => :root_en_url,
      '/fr/map/8/10/10' => :maps_en_url,
      '/fr/directory' => :directories_en_url
    }.each do |french_path, english_route|
      get french_path

      assert_response :ok
      assert_select 'html[lang="fr"]'
      assert_equal public_send(english_route),
                   css_select('head link[rel="alternate"][hreflang="x-default"]').sole['href']
    end
  end

  test 'should preserve the scroll of the public pages on a morphing refresh' do
    get '/en'

    assert_morphing_refresh_preserving_scroll
  end

  test 'should preserve the scroll of the back-office pages on a morphing refresh' do
    sign_in_with_role(:super_admin)

    get admin_merchant_syncs_path

    assert_morphing_refresh_preserving_scroll
  end

  test 'should keep the canonical URL on the configured host, whatever the requested host' do
    original_url_options = ApplicationController.default_url_options
    # As in production, where the host is configured.
    ApplicationController.default_url_options = { host: 'www.example.test' }

    # A page without its own canonical URL.
    get '/en/faq', headers: { 'Host' => 'forged.test' }

    assert_equal 'http://www.example.test/en/faq', css_select('link[rel="canonical"]').sole['href']
  ensure
    ApplicationController.default_url_options = original_url_options
  end

  test 'should keep the page, without the filters, in the canonical URL of the directories' do
    FactoryBot.create_list(:directory, Pagy::OPTIONS[:limit] + 1)

    get '/en/directory', params: { page: 2, category: 'food' }

    assert_equal directories_en_url(page: 2), css_select('link[rel="canonical"]').sole['href']
    assert_equal directories_fr_url(page: 2), css_select('link[rel="alternate"][hreflang="fr"]').sole['href']
  end

  test 'should leave the page out of the canonical URL of the first page' do
    get '/en/directory', params: { page: 1 }

    assert_equal directories_en_url, css_select('link[rel="canonical"]').sole['href']
  end

  test 'should only declare the available translations of an article' do
    # Simulate an article not translated in German: its row comes from the
    # default locale.
    stub_untranslated(Blog, 'cbdc-digital-euro', :de) do
      get '/de/blogs/cbdc-digital-euro'

      assert_equal blog_en_url('cbdc-digital-euro'), css_select('link[rel="canonical"]').sole['href']
      assert_equal %w[en es fr it pt x-default],
                   css_select('head link[rel="alternate"][hreflang]').pluck('hreflang').sort
    end

    # Translated in Spanish: its own URL is canonical and declared, along with
    # the German, Italian and Portuguese translations.
    get '/es/blogs/cbdc-digital-euro'

    assert_equal blog_es_url('cbdc-digital-euro'), css_select('link[rel="canonical"]').sole['href']
    assert_equal %w[de en es fr it pt x-default],
                 css_select('head link[rel="alternate"][hreflang]').pluck('hreflang').sort
  end

  test 'should keep a translated article as canonical' do
    get '/es/blogs/cbdc-digital-euro'

    assert_equal blog_es_url('cbdc-digital-euro'), css_select('link[rel="canonical"]').sole['href']
  end

  private

  # Turbo only reads the first tag of a setting: a second one is ignored.
  def assert_morphing_refresh_preserving_scroll
    assert_response :ok
    assert_equal 'morph', css_select('meta[name="turbo-refresh-method"]').sole['content']
    assert_equal 'preserve', css_select('meta[name="turbo-refresh-scroll"]').sole['content']
  end

  # The social networks only accept absolute URLs.
  def assert_share_image(path, card:)
    url = "http://www.example.com#{path}"

    assert_equal url, css_select('meta[property="og:image"]').sole['content']
    assert_equal url, css_select('meta[name="twitter:image"]').sole['content']
    assert_equal card, css_select('meta[name="twitter:card"]').sole['content']
  end
end
