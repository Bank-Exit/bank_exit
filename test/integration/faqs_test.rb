require 'test_helper'

class FAQsTest < ActionDispatch::IntegrationTest
  test 'should list the Lightning companion app question in every locale' do
    I18n.available_locales.each do |locale|
      get "/#{locale}/faq"

      assert_response :ok
      assert_select '#lightning_companion_app summary h3', count: 1
    end
  end
end
