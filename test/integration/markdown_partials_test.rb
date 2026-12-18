require 'test_helper'

class MarkdownPartialsTest < ActionDispatch::IntegrationTest
  test 'should post-process the HTML of a Markdown partial once' do
    get '/en/tutorials/session-messaging'

    assert_response :ok
    assert_select '.prose .prose', count: 0
    assert_select '.prose li a[href="https://getsession.org/android"][target="_blank"]'
  end
end
