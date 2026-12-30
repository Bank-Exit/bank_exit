require 'test_helper'

class ClipboardTest < ActionDispatch::IntegrationTest
  test 'should use native copy buttons outside disclosure summaries' do
    get '/en/contacts/Email'

    assert_response :ok
    assert_select 'button[type="button"][data-controller="clipboard"]', count: 2
    assert_select 'div[data-controller="clipboard"]', count: 0
    assert_select 'summary [data-controller="clipboard"]', count: 0
    assert_select 'button[data-controller="clipboard"] + details > summary', count: 2
  end
end
