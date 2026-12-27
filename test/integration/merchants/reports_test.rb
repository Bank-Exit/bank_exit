require 'test_helper'

module Merchants
  class ReportsTest < ActionDispatch::IntegrationTest
    setup do
      @merchant = FactoryBot.create(:merchant, original_identifier: 'abc123')
    end

    test 'should not display the report form of an unknown merchant' do
      get '/en/merchants/unknown/report/new', as: :turbo_stream

      assert_response :not_found
    end

    test 'should neither display nor report a deleted merchant' do
      @merchant.update!(deleted_at: 1.hour.ago)

      get "/en/merchants/#{@merchant.identifier}/report/new", as: :turbo_stream

      assert_response :not_found

      post_report(description: '')

      assert_response :not_found
    end

    test 'should redirect the HTML report form to the merchant' do
      get "/en/merchants/#{@merchant.identifier}/report/new"

      assert_redirected_to "/en/merchants/#{@merchant.to_param}"
    end

    test 'should label the description field for screen readers' do
      get "/en/merchants/#{@merchant.identifier}/report/new", as: :turbo_stream

      label = form.at_css('label[for="merchant_report_description"]')

      assert_includes label.text, 'Description'
      assert_includes label['class'], 'sr-only'
    end

    test 'should name the modal after the merchant' do
      get "/en/merchants/#{@merchant.identifier}/report/new", as: :turbo_stream

      title_id = form.at_css('dialog')['aria-labelledby']

      assert_equal @merchant.name, form.at_css("##{title_id}").text.strip
    end

    test 'should report the merchant on GitHub and by email' do
      stub_request(:post, /api.github.com/).with(body: github_issue.to_json)

      assert_enqueued_mail(MerchantMailer, :send_report_merchant) { post_report(description: 'Foobar') }

      assert_response :ok
      assert_equal I18n.t('merchants.reports.create.notice', locale: :en), flash[:notice]
    end

    test 'should report the merchant by email when GitHub fails' do
      stub_request(:post, /api.github.com/).to_return_json(body: { message: 'Foobar error' }, status: 422)

      assert_enqueued_mail(MerchantMailer, :send_report_merchant) { post_report(description: 'Foobar') }

      assert_response :ok
      assert_equal I18n.t('merchants.reports.create.notice', locale: :en), flash[:notice]
      assert_nil flash[:alert]
    end

    test 'should require a description' do
      assert_no_enqueued_mail(MerchantMailer, :send_report_merchant) { post_report(description: '') }

      assert_response :unprocessable_content
      assert_nil flash[:alert]
    end

    test 'should pretend to report the merchant when the captcha is filled' do
      assert_no_enqueued_mail(MerchantMailer, :send_report_merchant) do
        post_report(description: 'Foobar', nickname: 'bot')
      end

      assert_response :ok
      assert_equal I18n.t('merchants.reports.create.notice', locale: :en), flash[:notice]
    end

    private

    def post_report(**merchant_report)
      post "/en/merchants/#{@merchant.identifier}/report", params: { merchant_report: merchant_report },
                                                           as: :turbo_stream
    end

    def form
      Nokogiri::HTML5.fragment(response.body)
    end

    def github_issue
      {
        title: "Anomaly on merchant: `#{@merchant.name}`",
        body: <<~MARKDOWN,
          An anomaly has been identified on the **#{@merchant.name}** merchant. Please take a look and update on OpenStreetMap accordingly:

          > Foobar

          ---

          - Merchant on Bank-Exit: http://example.test/en/merchants/#{@merchant.to_param}
          - Merchant on OpenStreetMap: https://www.openstreetmap.org/abc123

          *Note: this issue has been automatically opened from bank-exit website using the Github API.*
        MARKDOWN
        labels: ['merchant', 'anomaly', I18n.t(:en, scope: 'languages', locale: :en)]
      }
    end
  end
end
