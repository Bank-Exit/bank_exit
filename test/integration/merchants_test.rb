require 'test_helper'

class MerchantsTest < ActionDispatch::IntegrationTest
  setup do
    @merchant = FactoryBot.create(:merchant, :with_address, :with_opening_hours, :with_geometry_polygon,
                                  :with_all_contacts, :with_logo, :with_banner)
  end

  test 'should redirect a merchant without locale to its English page' do
    get "/merchants/#{@merchant.identifier}"

    assert_redirected_to merchant_en_path(@merchant.identifier)
  end

  test 'should redirect an unknown merchant to the map' do
    get '/merchants/fakeID'

    assert_redirected_to merchant_en_path('fakeID')

    follow_redirect!

    assert_response :moved_permanently
    assert_redirected_to maps_en_path
  end

  test 'should display a deleted merchant in debug mode' do
    @merchant.update!(deleted_at: 1.hour.ago)

    get "/merchants/#{@merchant.identifier}", params: { debug: 'true' }

    assert_redirected_to merchant_en_path(@merchant.identifier, debug: true)

    follow_redirect!

    assert_response :ok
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
