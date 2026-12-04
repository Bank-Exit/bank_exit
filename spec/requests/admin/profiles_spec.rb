require 'rails_helper'

RSpec.describe 'Admin::Users' do
  describe 'GET /admin/profile/edit' do
    subject { get '/admin/profile/edit' }

    context 'when logged in' do
      include_context 'with user role', :admin
      it_behaves_like 'access granted'
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end
  end

  describe 'PATCH /admin/profile' do
    subject(:action) { patch '/admin/profile', params: valid_params }

    let(:valid_params) { { user: { email_address: 'newemail@demo.test' } } }

    context 'when logged in' do
      include_context 'with user role', :admin
      it_behaves_like 'access granted with redirection' do
        let(:redirection_url) { admin_root_path }
        let(:flash_notice) { I18n.t('admin.profiles.update.notice') }

        it { expect { action }.to change { current_user.reload.email_address }.to 'newemail@demo.test' }
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end

    context 'when the password changes' do
      subject(:action) { patch '/admin/profile', params: password_params }

      include_context 'with user role', :admin

      let(:password_params) do
        { user: { password: 'new password', password_confirmation: 'new password' } }
      end
      let!(:other_session) { current_user.sessions.create! }

      before { action }

      it { expect(response).to redirect_to admin_root_path }
      it { expect(Session.exists?(other_session.id)).to be false }

      it 'keeps the current session logged in' do
        get '/admin/profile/edit'
        expect(response).to have_http_status :ok
      end
    end
  end
end
