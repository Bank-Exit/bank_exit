require 'test_helper'

class EcosystemsTest < ActionDispatch::IntegrationTest
  test 'should display the logo and the link of an ecosystem item' do
    FactoryBot.create(:ecosystem_item, name_en: 'Wallet', url: 'https://example.com/wallet',
                                       picture: Rack::Test::UploadedFile.new(file_fixture('1x1.png'), 'image/png'))

    get '/en/ecosystem'

    assert_select 'a.card[href="https://example.com/wallet"]' do
      assert_select 'h2', text: 'Wallet'
      assert_select 'img[src*="1x1.png"]'
    end
  end

  test 'should link to the back-office ecosystem items when allowed' do
    item = FactoryBot.create(:ecosystem_item)
    sign_in_with_role(:admin)

    get '/en/ecosystem'

    assert_select 'a[href="/en/admin/ecosystem_items"]'
    assert_select %(a[href="/en/admin/ecosystem_items/#{item.id}/edit"])
  end
end
