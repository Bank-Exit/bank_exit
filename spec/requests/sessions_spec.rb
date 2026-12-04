require 'rails_helper'

RSpec.describe 'Sessions' do
  describe 'GET /session' do
    subject! { get '/session' }

    it 'redirects to new session form' do
      follow_redirect!
      expect(response).to redirect_to new_session_path
    end
  end

  TEST_LOCALES.each do |locale|
    describe "GET /#{locale}/session" do
      subject! { get "/#{locale}/session" }

      it { expect(response).to redirect_to send("new_session_#{locale}_path") }
    end

    describe "GET /#{locale}/session/new" do
      subject { get "/#{locale}/session/new" }

      context 'when already logged in' do
        include_context 'with user role', :admin
        it_behaves_like 'access granted with redirection' do
          let(:redirection_url) { send("admin_root_#{locale}_path") }
        end
      end

      context 'when logged out' do
        include_context 'without login'
        it_behaves_like 'access granted'
      end
    end

    describe "POST /#{locale}/session" do
      subject(:action) { post "/#{locale}/session", params: params }

      context 'when credentials are missing' do
        let(:params) { { session: { email_address: '', password: '' } } }

        before { action }

        it { expect(response).to have_http_status :redirect }
        it { expect(flash[:alert]).to eq I18n.t('sessions.create.alert', locale: locale) }
      end

      context 'when credentials are invalid' do
        let(:params) do
          { session: { email_address: 'fake@demo.test', password: 'fake' } }
        end

        before { action }

        it { expect(response).to have_http_status :redirect }
        it { expect(flash[:alert]).to eq I18n.t('sessions.create.alert', locale: locale) }
      end

      context 'when credentials are valid' do
        before do
          create :user, email_address: 'foobar@demo.test', password: 'password', enabled: enabled
          action
        end

        let(:params) do
          { session: { email_address: 'foobar@demo.test', password: 'password' } }
        end

        context 'when user is enabled' do
          let(:enabled) { true }

          it { expect(response).to redirect_to send("admin_root_#{locale}_path") }

          it 'expires the session cookie' do
            expires = response.headers['Set-Cookie'].to_s[/session_id=[^\n]*expires=([^;\n]+)/i, 1]
            expect(Time.zone.parse(expires)).to be_within(1.minute).of(Session::DURATION.from_now)
          end

          it 'stores the IP hashed with a secret key', :aggregate_failures do
            expect(Session.last.ip_address).to match(/\A\h{64}\z/)
            expect(Session.last.ip_address).not_to eq Digest::SHA256.hexdigest('127.0.0.1')
          end
        end

        context 'when user is not enabled' do
          let(:enabled) { false }

          it { expect(response).to have_http_status :redirect }
          it { expect(flash[:alert]).to eq I18n.t('sessions.create.alert', locale: locale) }
        end
      end
    end

    describe "DELETE /#{locale}/session" do
      subject! { delete "/#{locale}/session" }

      it { expect(response).to redirect_to send("new_session_#{locale}_path") }
    end
  end
end
