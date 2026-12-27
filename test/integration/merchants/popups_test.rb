require 'test_helper'

module Merchants
  class PopupsTest < ActionDispatch::IntegrationTest
    test 'should redirect the popup without locale to its English version' do
      merchant = FactoryBot.create(:merchant)

      get "/merchants/#{merchant.identifier}/popup"

      assert_redirected_to "/en/merchants/#{merchant.identifier}/popup"
    end

    test 'should prepare the hidden distance to the visitor' do
      merchant = FactoryBot.create(:merchant)

      get "/en/merchants/#{merchant.identifier}/popup"

      assert_select '#map_popup [data-nearby-distance][hidden] [data-distance]', text: '{distance} from you'
    end

    test 'should display the logo, the banner and the opening hours' do
      merchant = FactoryBot.create(:merchant, :with_logo, :with_banner,
                                   opening_hours: 'Mo-Fr 10:00-12:00,14:00-18:00; Su off')

      get "/en/merchants/#{merchant.identifier}/popup"

      assert_response :ok
      assert_includes response.body, 'object-cover'
      assert_includes response.body, "Logo for #{merchant.name}"
      assert_includes response.body, '14:00 – 18:00'
    end

    test 'should display the KYC badge, the delivery and the itinerary link' do
      merchant = FactoryBot.create(:merchant, :with_latlon, ask_kyc: true, delivery: true, delivery_zone: 'Paris area')

      get "/en/merchants/#{merchant.identifier}/popup"

      assert_select '.kyc-badge-xs.kyc-badge-error'
      assert_includes response.parsed_body.text.squish, '(Paris area)'
      assert_select %(a[href="/en/merchants/#{merchant.to_param}/itinerary/new"])
    end

    test 'should display the no KYC badge' do
      merchant = FactoryBot.create(:merchant, ask_kyc: false)

      get "/en/merchants/#{merchant.identifier}/popup"

      assert_select '.kyc-badge-xs.kyc-badge-success'
    end

    test 'should tell when the merchant is open in its local time' do
      travel_to Time.find_zone!('Europe/Paris').parse('2026-12-07 11:00')

      visit_popup_with_opening_hours

      assert_includes opening_status, '10:00 – 18:00'
      assert_includes opening_status, I18n.t('opening_hours.open_now', locale: :en)
      assert_includes opening_status, I18n.t('opening_hours.open_now_disclaimer', locale: :en)
      assert_not_includes opening_status, '09:00 – 12:00'
    end

    test 'should not tell when the merchant is closed in its local time' do
      travel_to Time.find_zone!('Europe/Paris').parse('2026-12-07 20:00')

      visit_popup_with_opening_hours

      assert_empty opening_status
      assert_includes response.body, '10:00 – 18:00'
    end

    test 'should display the rating of the merchant' do
      merchant = FactoryBot.create(:comment).commentable

      get "/en/merchants/#{merchant.identifier}/popup"

      assert_response :ok
      assert_includes response.body, '4/5'
    end

    test 'should not display the rating of the merchant when every comment is flagged' do
      merchant = FactoryBot.create(:comment, :flagged).commentable

      get "/en/merchants/#{merchant.identifier}/popup"

      assert_response :ok
      assert_select '.rating', count: 0
    end

    test 'should not display the rating of the merchant when the comments are disabled' do
      merchant = FactoryBot.create(:comment).commentable

      with_feature(:comments, false) { get "/en/merchants/#{merchant.identifier}/popup" }

      assert_response :ok
      assert_select '.rating', count: 0
    end

    test 'should not find the popup of a deleted merchant' do
      merchant = FactoryBot.create(:merchant, :deleted)

      get "/en/merchants/#{merchant.identifier}/popup"

      assert_response :not_found
    end

    test 'should not find the popup of an unknown merchant' do
      get '/en/merchants/unknown/popup'

      assert_response :not_found
    end

    private

    def visit_popup_with_opening_hours
      merchant = FactoryBot.create(:merchant, country: 'FR', opening_hours: 'Sa 09:00-12:00; Mo-Fr 10:00-18:00')

      get "/en/merchants/#{merchant.identifier}/popup"
    end

    def opening_status
      css_select('dl > .tooltip').text.squish
    end
  end
end
