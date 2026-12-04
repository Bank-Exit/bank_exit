require 'rails_helper'

RSpec.describe 'Admin::Users' do
  describe 'GET /admin/profile/edit' do
    subject(:action) { get '/admin/profile/edit' }

    context 'when logged in' do
      include_context 'with user role', :admin
      it_behaves_like 'access granted'

      it 'explains that the current password is always required' do
        action
        expect(response.parsed_body.text).to include(I18n.t('admin.profiles.edit.password_challenge_hint'))
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end
  end

  describe 'PATCH /admin/profile' do
    subject(:action) { patch '/admin/profile', params: valid_params }

    let(:valid_params) { { user: { email_address: 'newemail@demo.test', password_challenge: 'password' } } }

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
        { user: { password: 'new password', password_confirmation: 'new password', password_challenge: 'password' } }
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

    {
      'without the current password' => {},
      'with a wrong current password' => { password_challenge: 'wrong password' }
    }.each do |description, challenge_params|
      context "when updating #{description}" do
        subject(:action) do
          patch '/admin/profile', params: { user: { email_address: 'newemail@demo.test', **challenge_params } }
        end

        include_context 'with user role', :admin

        it { expect { action }.not_to(change { current_user.reload.email_address }) }

        it 'renders the form with an error', :aggregate_failures do
          action
          expect(response).to have_http_status :unprocessable_content
          expect(response.parsed_body.text).to include(I18n.t('errors.messages.invalid'))
        end
      end
    end
  end
end
