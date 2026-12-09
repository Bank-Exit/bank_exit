require 'test_helper'

class SessionsTest < ActionDispatch::IntegrationTest
  test 'should render the login page after a failed login submitted by Turbo' do
    post '/en/session',
         params: { session: { email_address: 'unknown@demo.test', password: 'unknown' } },
         headers: turbo_form_headers
    follow_redirect!(headers: turbo_form_headers)

    assert_response :ok
    assert_select 'header'
  end

  test 'should render the login page after a logout submitted by Turbo' do
    sign_in_as FactoryBot.create(:user, enabled: true)

    delete '/en/session', headers: turbo_form_headers
    follow_redirect!(headers: turbo_form_headers)

    assert_response :ok
    assert_select 'header'
  end

  private

  # Turbo submits the forms, and follows their redirection, with this header.
  # A new hash each time: the request helpers modify it.
  def turbo_form_headers
    { 'Accept' => 'text/vnd.turbo-stream.html, text/html, application/xhtml+xml' }
  end
end
