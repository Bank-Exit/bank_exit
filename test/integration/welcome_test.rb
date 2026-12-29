require 'test_helper'

class WelcomeTest < ActionDispatch::IntegrationTest
  test 'should group the three Lightning variants in one avatar group' do
    get '/en'

    assert_select '#ln-variants.avatar-group img', count: 3
    assert_select '#ln-variants img[src*="logo-lightning"]', count: 3
    assert_select '#ln-variants img[src*="logo-lightning_companion_app"]', count: 1
    assert_select '#ln-variants img[src*="logo-lightning_contactless"]', count: 1
  end

  test 'should present a sample of the Monero merchants without KYC in France' do
    merchant = FactoryBot.create(:merchant, :monero, country: 'FR', ask_kyc: false, description: 'Fresh bread')
    FactoryBot.create(:merchant, :monero, country: 'FR', ask_kyc: true, name: 'KYC shop')

    get '/en'

    assert_select %(#featured_merchants a[href="/en/merchants/#{merchant.to_param}"]), count: 1, text: /Fresh bread/
    assert_not_includes response.body, 'KYC shop'
  end

  [true, false].each do |enabled|
    state = enabled ? 'enabled' : 'disabled'

    test "should #{'not ' unless enabled}show the environment ribbon when the feature is #{state}" do
      with_feature(:ribbon, enabled) { get '/en' }

      assert_select '#ribbon .env', count: enabled ? 1 : 0, text: 'Test'
    end
  end

  test 'should show the snow when Christmas time is forced from the URL' do
    travel_to Date.new(2026, 5, 1)

    with_feature(:snowflakes, false) { get '/en', params: { christmas: 'true' } }

    assert_includes response.body, 'snow-stack'
  end

  test 'should not show the snow when Christmas time is not forced' do
    travel_to Date.new(2026, 5, 1)

    with_feature(:snowflakes, false) { get '/en', params: { christmas: 'false' } }

    assert_not_includes response.body, 'snow-stack'
  end

  test 'should preload the displayed hero banner' do
    get '/en'

    banner = css_select('section.hero').sole['class'][/bg-banner-(\d)/, 1]
    landscape, portrait = css_select('head link[rel="preload"][as="image"]').to_a

    assert_match %r{/banners/home/#{banner}-\h+\.webp\z}, landscape['href']
    assert_match %r{/banners/home/#{banner}-portrait-\h+\.webp\z}, portrait['href']
    assert_equal "not all and #{portrait['media']}", landscape['media']
    assert_not_includes response.headers['link'].to_s, '/banners/home/'
  end

  test 'should link to the main content' do
    get '/en'

    assert_equal 'Skip to content', css_select('a[href="#main"]').sole.text.strip
    assert_select 'main#main'
    assert_select 'nav[aria-label="Main navigation"] #main_menu'
  end

  test 'should translate the accessible names' do
    get '/fr'

    assert_equal 'Rechercher', css_select('button[commandfor="search_modal"]').first['aria-label']
    assert_equal 'Menu', css_select('button[popovertarget="main_menu"]').first['aria-label']
    assert_equal 'Thème', css_select('[role="radiogroup"]').first['aria-label']
    assert_equal 'Langue : Français', css_select('button[popovertarget="popover-language"]').first['aria-label']
    assert_not_includes css_select('#popover-language').first['class'], 'dropdown-top'
  end

  test 'should hide the coin logos next to their name' do
    get '/en'

    assert_equal '', css_select('#main_menu a[href*="coins"] img').first['alt']
  end

  test 'should name the map preview link' do
    get '/en'

    preview = css_select('#main_menu a:has(img[src*="projects/map/banner"])').first

    assert_equal 'Access the map', preview.text.squish
    assert_equal [''], preview.css('img').pluck('alt').uniq
  end

  test 'should name the links of the floating menu' do
    sign_in_as FactoryBot.create(:user, role: :super_admin)

    get '/en'

    assert_equal I18n.t('application.nav.admin_area', locale: :en),
                 css_select('.fab a[href="/en/admin"]').first['aria-label']
    assert_equal 'Logout', css_select('.fab a[data-turbo-method="delete"]').first['aria-label']
  end

  test 'should name the modals after their title' do
    get '/en'

    assert_equal 'Help', css_select('#modal_help_title').sole.text.strip
    assert_equal 'modal_help_title', css_select('dialog#modal_help').sole['aria-labelledby']
    assert_nil css_select('dialog#turbo-confirm').sole['aria-labelledby']
  end

  test 'should name the auto theme radio after the system theme' do
    get '/en'

    assert_equal 'Switch to system theme', css_select('input[name="theme"][value="auto"]').sole['aria-label']
  end
end
