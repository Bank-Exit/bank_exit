require 'test_helper'

class PWATest < ActionDispatch::IntegrationTest
  I18n.available_locales.each do |locale|
    test "should describe the #{locale} application" do
      get "/#{locale}/manifest.json"

      assert_response :ok
      assert_equal "/#{locale}/?source=pwa", manifest['start_url']
      assert_equal I18n.t('seo.default.description', locale: locale), manifest['description']
    end

    test "should give a translated screenshot for computers and phones in #{locale}" do
      get "/#{locale}/manifest.json"

      screenshots = manifest['screenshots'].to_h { it.values_at('form_factor', 'src') }

      expected = {
        'wide' => "/pwa/screenshot-wide-#{locale}.jpg",
        'narrow' => "/pwa/screenshot-narrow-#{locale}.jpg"
      }

      assert_equal expected, screenshots
      screenshots.each_value { assert_path_exists Rails.public_path.join(it.delete_prefix('/')) }
    end

    test "should give an icon of each size for any shape and for the launcher masks in #{locale}" do
      get "/#{locale}/manifest.json"

      icons = manifest['icons'].map { it.values_at('purpose', 'sizes') }

      assert_contains_exactly [%w[any 192x192], %w[any 512x512], %w[maskable 192x192], %w[maskable 512x512]], icons
      # `image_path` raises on a missing asset: the icons exist.
      manifest['icons'].each do |icon|
        assert_match %r{\A/assets/pwa/icon-(fr|en)-(maskable-)?\d+x\d+-\w+\.png\z}, icon['src']
      end
    end
  end

  test 'should fall back to the default locale in the manifest' do
    get '/manifest.json'

    assert_equal '/en/?source=pwa', manifest['start_url']
  end

  test 'should ignore an unknown locale in the manifest' do
    get '/manifest.json', params: { locale: '/example.com' }

    assert_equal '/en/?source=pwa', manifest['start_url']
  end

  test 'should serve the service worker' do
    get '/service-worker.js'

    assert_response :ok
    assert_equal 'text/javascript', response.media_type
  end

  test 'should display the offline page without recording it in the analytics' do
    calls = with_feature(:analytics, true) do
      count_calls(ActiveAnalytics, :record_request) { get '/offline' }
    end

    assert_response :ok
    assert_equal '', css_select('a.retry').sole['href']
    assert_equal 0, calls
  end

  { fr: 'fr', en: 'en', de: 'en' }.each do |locale, logo|
    test "should use the #{logo} apple touch icon in #{locale}" do
      get "/#{locale}"

      assert_match %r{/assets/pwa/apple-touch-icon-#{logo}-\w+\.png\z},
                   css_select('link[rel="apple-touch-icon"]').sole['href']
    end
  end

  private

  def manifest
    response.parsed_body
  end
end
