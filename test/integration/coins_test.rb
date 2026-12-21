require 'test_helper'

class CoinsTest < ActionDispatch::IntegrationTest
  test 'should redirect the HTML coin to the home page' do
    get '/en/coins/monero'

    assert_redirected_to root_en_path
  end
end
