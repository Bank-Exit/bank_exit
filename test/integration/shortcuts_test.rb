require 'test_helper'

class ShortcutsTest < ActionDispatch::IntegrationTest
  test 'should redirect /asdb to the external ASDB website' do
    get '/asdb'

    assert_redirected_to 'https://libre-market.com/asdb'
  end

  I18n.available_locales.each do |locale|
    test "should redirect /#{locale}/asdb to the article of the 2026 assembly" do
      get "/#{locale}/asdb"

      assert_redirected_to "/#{locale}/blogs/bank-exit-assembly-2026"
    end
  end
end
