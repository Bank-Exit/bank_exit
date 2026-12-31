require 'test_helper'

class MerchantsTest < ActionDispatch::IntegrationTest
  # Badge by value of `ask_kyc`.
  KYC_BADGES = { true => 'kyc-badge-error', false => 'kyc-badge-success' }.freeze

  setup do
    @merchant = FactoryBot.create(:merchant, :with_opening_hours, :with_geometry_polygon, :with_all_contacts,
                                  :with_logo, :with_banner)
  end

  test 'should redirect a merchant without locale to its English page' do
    get "/merchants/#{@merchant.identifier}"

    assert_redirected_to merchant_en_path(@merchant.identifier)
  end

  test 'should redirect an unknown merchant to the map' do
    get '/merchants/unknown'

    assert_redirected_to merchant_en_path('unknown')

    follow_redirect!

    assert_response :moved_permanently
    assert_redirected_to maps_en_path
  end

  test 'should redirect a legacy way identifier to its canonical URL' do
    merchant = FactoryBot.create(
      :merchant, identifier: '123', original_identifier: 'way/123', name: 'Way Shop'
    )

    get '/en/merchants/123-way-shop', params: { utm_source: 'newsletter' }

    assert_response :moved_permanently
    assert_redirected_to merchant_en_path(merchant, utm_source: 'newsletter')
  end

  test 'should redirect a node with an old slug to its canonical URL' do
    @merchant.update!(name: 'Current Shop')

    get "/en/merchants/#{@merchant.identifier}-old-shop"

    assert_response :moved_permanently
    assert_redirected_to merchant_en_path(@merchant)
  end

  test 'should redirect a node with a wrong slug to its canonical URL' do
    get "/en/merchants/#{@merchant.identifier}-farfelu"

    assert_response :moved_permanently
    assert_redirected_to merchant_en_path(@merchant)
  end

  %i[super_admin admin].each do |role|
    test "should display a deleted merchant in debug mode to a #{role}" do
      @merchant.update!(deleted_at: 1.hour.ago)
      sign_in_with_role(role)

      get "/merchants/#{@merchant.to_param}", params: { debug: 'true' }

      assert_redirected_to merchant_en_path(@merchant, debug: true)

      follow_redirect!

      assert_response :ok
    end
  end

  test 'should load the comments of an available merchant' do
    with_feature(:comments, true) { get "/en/merchants/#{@merchant.to_param}" }

    assert_response :ok
    assert_select %(turbo-frame#comments_wrapper[src$="/merchants/#{@merchant.to_param}/comments"])
  end

  test 'should not load the comments of a deleted merchant in debug mode' do
    @merchant.update!(deleted_at: 1.hour.ago)
    sign_in_with_role(:admin)

    with_feature(:comments, true) do
      get "/en/merchants/#{@merchant.to_param}", params: { debug: 'true' }
    end

    assert_response :ok
    assert_select 'turbo-frame#comments_wrapper', count: 0
  end

  [
    ['an anonymous visitor', nil],
    ['a publisher', :publisher],
    ['a moderator', :moderator]
  ].each do |description, role|
    test "should not display a deleted merchant in debug mode to #{description}" do
      @merchant.update!(deleted_at: 1.hour.ago)
      sign_in_with_role(role) if role

      get "/en/merchants/#{@merchant.to_param}", params: { debug: 'true' }

      assert_response :found
      assert_redirected_to maps_en_path
      assert_equal I18n.t('merchants.show.alert', locale: :en), flash[:alert]
    end
  end

  test 'should redirect a deleted merchant to the map' do
    @merchant.update!(deleted_at: 1.hour.ago)

    get "/merchants/#{@merchant.identifier}"

    assert_redirected_to merchant_en_path(@merchant.identifier)

    follow_redirect!

    assert_response :found
    assert_redirected_to maps_en_path
    assert_equal I18n.t('merchants.show.alert', locale: :en), flash[:alert]
  end

  { 'with a banner' => [:with_banner], 'without banner' => [] }.each do |layout, traits|
    test "should warn about a deleted and outdated merchant #{layout}" do
      merchant = FactoryBot.create(:merchant, *traits, deleted_at: Time.zone.local(2026, 1, 15, 12),
                                                       last_survey_on: Date.new(2015, 3, 1))
      sign_in_with_role(:admin)

      get "/en/merchants/#{merchant.to_param}", params: { debug: 'true' }

      assert_select '.admonition-error', text: /#{I18n.l(Date.new(2026, 1, 15))}/
      assert_select %(#merchant_outdated_warning span[title="#{I18n.l(Date.new(2015, 3, 1))}"])
    end

    test "should offer to report the wrong information of an outdated merchant #{layout}" do
      merchant = FactoryBot.create(:merchant, *traits, last_survey_on: Date.new(2015, 3, 1))

      get "/en/merchants/#{merchant.to_param}"

      report_link = %(a[href="/en/merchants/#{merchant.to_param}/report/new"][data-turbo-stream])

      assert_select "#merchant_outdated_warning #{report_link}", text: /Report wrong information/
    end

    test "should not warn about a merchant surveyed recently #{layout}" do
      merchant = FactoryBot.create(:merchant, *traits, last_survey_on: 1.month.ago.to_date)

      get "/en/merchants/#{merchant.to_param}"

      assert_select '#merchant_outdated_warning', count: 0
    end

    test "should share the link of a merchant, or by email without share sheet, #{layout}" do
      merchant = FactoryBot.create(:merchant, *traits, name: 'Fresh Bakery')
      url = "http://www.example.com/en/merchants/#{merchant.to_param}"

      get "/en/merchants/#{merchant.to_param}"

      link = css_select('a[data-controller~="share"]').sole

      assert_equal 'Share', link['aria-label']
      assert_equal 'Fresh Bakery', link['data-share-title-value']
      assert_includes link['data-share-text-value'], 'Fresh Bakery'
      assert_equal url, link['data-share-url-value']
      assert_includes CGI.unescape(link['href']), url
    end

    test "should guide the first payment of a merchant #{layout}" do
      merchant = FactoryBot.create(:merchant, :monero, *traits)

      get "/en/merchants/#{merchant.to_param}"

      assert_select '#first_payment a[href="/en/journey#pay"]'
    end

    KYC_BADGES.each do |ask_kyc, badge|
      test "should show the KYC badge of a merchant asking KYC at #{ask_kyc} #{layout}" do
        merchant = FactoryBot.create(:merchant, *traits, ask_kyc: ask_kyc)

        get "/en/merchants/#{merchant.to_param}"

        assert_select ".kyc-badge-xl.#{badge}", count: 1
      end
    end

    test "should show the companion app logo instead of the classic Lightning one #{layout}" do
      merchant = FactoryBot.create(:merchant, :lightning_companion_app, *traits)

      get "/en/merchants/#{merchant.to_param}"

      lightning_logos = css_select('img').pluck('src').grep(/logo-lightning/)

      assert_equal 1, lightning_logos.size
      assert_includes lightning_logos.sole, 'logo-lightning_companion_app'
    end

    test "should show the classic Lightning logo without the companion app variant #{layout}" do
      merchant = FactoryBot.create(:merchant, :lightning, *traits)

      get "/en/merchants/#{merchant.to_param}"

      lightning_logos = css_select('img').pluck('src').grep(/logo-lightning/)

      assert_equal 1, lightning_logos.size
      assert_not_includes lightning_logos.sole, 'companion_app'
    end
  end

  test 'should show the companion app logo only in the popup of a companion app merchant' do
    merchant = FactoryBot.create(:merchant, :lightning_companion_app)

    get "/en/merchants/#{merchant.to_param}/popup"

    lightning_logos = css_select('img').pluck('src').grep(/logo-lightning/)

    assert_equal 1, lightning_logos.size
    assert_includes lightning_logos.sole, 'logo-lightning_companion_app'
  end

  test 'should answer the Lightning companion app question on the merchant page' do
    get "/en/merchants/#{@merchant.to_param}"

    assert_select '#lightning_companion_app summary h3',
                  text: "Classic Lightning or with a dedicated app: what's the difference?"
  end

  test 'should link a merchant to the page of its country' do
    merchant, = FactoryBot.create_list(:merchant, Merchant::COUNTRY_PAGE_MIN_MERCHANTS, country: 'FR')

    get "/en/merchants/#{merchant.to_param}"

    assert_select 'a[href="/en/countries/fr"]'
  end

  test 'should not link a merchant to the page of a country with too few merchants' do
    merchant = FactoryBot.create(:merchant, country: 'CH')

    get "/en/merchants/#{merchant.to_param}"

    assert_select 'a[href="/en/countries/ch"]', count: 0
  end

  test 'should not guide the first payment of a merchant without coin' do
    merchant = FactoryBot.create(:merchant)

    get "/en/merchants/#{merchant.to_param}"

    assert_select '#first_payment', count: 0
  end

  test 'should show the delivery zone and the itinerary of a merchant' do
    merchant = FactoryBot.create(:merchant, :with_latlon, delivery: true, delivery_zone: 'Paris area')

    get "/en/merchants/#{merchant.to_param}"

    assert_includes response.parsed_body.text.squish, "#{I18n.t('merchants.show.home_delivery')} ( Paris area )"
    assert_select %(a[href="/en/merchants/#{merchant.to_param}/itinerary/new"])
  end

  %i[super_admin admin].each do |role|
    test "should offer the actions allowed to a #{role} on a deleted merchant" do
      @merchant.update!(deleted_at: 1.hour.ago)
      sign_in_with_role(role)

      get "/en/merchants/#{@merchant.to_param}", params: { debug: 'true' }

      links = {
        'edit' => "/en/admin/merchants/#{@merchant.to_param}/edit",
        'reactivate' => "/en/admin/merchants/#{@merchant.to_param}/reactivate",
        'destroy' => "/en/admin/merchants/#{@merchant.to_param}"
      }

      links.each do |action, href|
        assert_select %(a[href="#{href}"]), count: 1, message: action
      end
    end
  end

  test 'should summarize a merchant in the grid of the map' do
    merchant = FactoryBot.create(:merchant, :with_banner, ask_kyc: false, description: 'Fresh bread',
                                                          delivery: true, delivery_zone: 'Paris area')
    FactoryBot.create_list(:comment, 2, commentable: merchant, rating: 4)

    with_feature(:comments, true) { get '/en/map', params: { display: 'grid', search: merchant.name } }

    assert_select %(a.card[href="/en/merchants/#{merchant.to_param}"]) do
      assert_select 'figure img'
      assert_select '.kyc-badge-xs.kyc-badge-success'
      assert_select 'blockquote', text: 'Fresh bread'
      assert_select '.rating [title$="/5"]'
    end
  end

  # The synchronization is triggered from the back-office only,
  # see `Admin::Merchants::RefreshesController`.
  test 'should not synchronize the merchants from the public pages' do
    assert_no_enqueued_jobs only: CallableJob do
      assert_no_difference -> { MerchantSync.count } do
        post '/en/merchants/refresh', as: :turbo_stream
      end
    end
  end
end
