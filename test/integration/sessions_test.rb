require 'test_helper'

class SessionsTest < ActionDispatch::IntegrationTest
  CREDENTIALS = { email_address: 'foobar@example.com', password: 'password' }.freeze

  test 'should redirect the session without locale to the login form' do
    get '/session'
    follow_redirect!

    assert_redirected_to new_session_path
  end

  test 'should redirect the session to the login form' do
    get '/en/session'

    assert_redirected_to new_session_en_path
  end

  test 'should ask to log in when the requested URL is too long for the session cookie' do
    get '/en/admin/merchants', params: { query: 'a' * 4000 }

    assert_response :see_other
    assert_nil session[:return_to_after_authenticating]
  end

  test 'should redirect the login form to the back-office when logged in' do
    sign_in_as FactoryBot.create(:user, role: :admin)

    get '/en/session/new'

    assert_redirected_to admin_root_en_path
  end

  {
    'without credentials' => { email_address: '', password: '' },
    'with invalid credentials' => { email_address: 'unknown@example.com', password: 'unknown' },
    # `User.authenticate_by` raises an `ArgumentError` without password
    'without password' => { email_address: 'unknown@example.com' }
  }.each do |description, credentials|
    test "should not log in #{description}" do
      post '/en/session', params: { session: credentials }

      assert_response :redirect
      assert_equal I18n.t('sessions.create.alert', locale: :en), flash[:alert]
    end
  end

  test 'should not log in without session params' do
    post '/en/session'

    assert_response :redirect
    assert_equal I18n.t('sessions.create.alert', locale: :en), flash[:alert]
  end

  test 'should refuse the logins beyond the limit with a translated message' do
    # The test cache store is a null store, so the count is stubbed.
    stub_method(Rails.cache, :increment, ->(*) { 11 }) do
      post '/fr/session', params: { session: CREDENTIALS }
    end

    assert_redirected_to new_session_fr_path
    assert_equal I18n.t('sessions.create.rate_limited', locale: :fr), flash[:alert]
  end

  test 'should not count the viewed pages as logins' do
    counts = Hash.new(0)

    stub_method(Rails.cache, :increment, ->(_original, key, *) { counts[key] += 1 }) do
      11.times { get '/en/session/new' }
      post '/en/session', params: { session: CREDENTIALS }
    end

    assert_equal I18n.t('sessions.create.alert', locale: :en), flash[:alert]
  end

  test 'should not log in a disabled user' do
    FactoryBot.create(:user, **CREDENTIALS, enabled: false)

    post '/en/session', params: { session: CREDENTIALS }

    assert_response :redirect
    assert_equal I18n.t('sessions.create.alert', locale: :en), flash[:alert]
  end

  test 'should log in an enabled user to the back-office' do
    FactoryBot.create(:user, **CREDENTIALS, enabled: true)

    post '/en/session', params: { session: CREDENTIALS }

    assert_redirected_to admin_root_en_path
  end

  test 'should expire the session cookie' do
    FactoryBot.create(:user, **CREDENTIALS, enabled: true)

    post '/en/session', params: { session: CREDENTIALS }

    expires = response.headers['Set-Cookie'].to_s[/session_id=[^\n]*expires=([^;\n]+)/i, 1]

    assert_in_delta Session::DURATION.from_now, Time.zone.parse(expires), 1.minute
  end

  test 'should store the IP hashed with a secret key' do
    FactoryBot.create(:user, **CREDENTIALS, enabled: true)

    post '/en/session', params: { session: CREDENTIALS }

    assert_match(/\A\h{64}\z/, Session.last.ip_address)
    assert_not_equal Digest::SHA256.hexdigest('127.0.0.1'), Session.last.ip_address
  end

  test 'should log out to the login form' do
    sign_in_as FactoryBot.create(:user)

    assert_difference 'Session.count', -1 do
      delete '/en/session'
    end

    assert_redirected_to new_session_en_path
  end

  test 'should render the login page after a failed login submitted by Turbo' do
    post '/en/session',
         params: { session: { email_address: 'unknown@example.com', password: 'unknown' } },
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
