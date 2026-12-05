require 'rails_helper'

RSpec.describe 'Admin::Users' do
  let!(:user) { create :user }

  describe 'GET /admin/users' do
    subject { get '/admin/users' }

    before do
      create :user, :disabled
    end

    %i[super_admin].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access granted'
      end
    end

    %i[admin publisher moderator].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access denied'
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end
  end

  describe 'GET /admin/users/new' do
    subject { get '/admin/users/new' }

    %i[super_admin].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access granted'
      end
    end

    %i[admin publisher moderator].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access denied'
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end
  end

  describe 'POST /admin/users' do
    subject(:action) { post '/admin/users', params: valid_params }

    let(:valid_params) { { user: attributes_for(:user) } }

    %i[super_admin].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access granted with redirection' do
          let(:redirection_url) { admin_users_path }
          let(:flash_notice) { I18n.t('admin.users.create.notice') }
        end

        it { expect { action }.to change(User, :count).by(1) }
      end
    end

    %i[admin publisher moderator].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access denied'
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end
  end

  describe 'GET /admin/users/:id/edit' do
    subject { get "/admin/users/#{user.id}/edit" }

    %i[super_admin].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access granted'
      end
    end

    %i[admin publisher moderator].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access denied'
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end
  end

  describe 'PATCH /admin/users/:id' do
    subject { patch "/admin/users/#{user.id}", params: valid_params }

    let(:valid_params) { { user: { email_address: 'newemail@demo.test' } } }

    %i[super_admin].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access granted with redirection' do
          let(:redirection_url) { admin_users_path }
          let(:flash_notice) { I18n.t('admin.users.update.notice') }
        end
      end
    end

    %i[admin publisher moderator].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access denied'
      end

      context "when role is #{role} and updates its own role" do
        subject(:action) do
          patch "/admin/users/#{current_user.id}", params: { user: { role: :super_admin } }
        end

        include_context 'with user role', role
        it_behaves_like 'access denied'

        it { expect { action }.not_to(change { current_user.reload.role }) }
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end
  end

  describe 'DELETE /admin/users/:id' do
    subject(:action) { delete "/admin/users/#{user.id}" }

    %i[super_admin].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access granted with redirection' do
          let(:redirection_url) { admin_users_path }
          let(:flash_notice) { I18n.t('admin.users.destroy.notice') }
        end

        it { expect { action }.to change(User, :count).by(-1) }
      end
    end

    %i[admin publisher moderator].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access denied'
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end
  end

  describe 'POST /admin/users/:id/impersonate' do
    subject(:action) { post "/admin/users/#{user.id}/impersonate" }

    %i[super_admin].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access granted with redirection' do
          let(:redirection_url) { admin_dashboard_path }
        end
      end
    end

    %i[admin publisher moderator].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access denied'
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end
  end

  describe 'impersonation' do
    include_context 'with user role', :super_admin

    let(:impersonated_user) { create :user, role: :publisher }
    let(:back_to_true_account) { I18n.t('admin.pretender_message.back_to_true_account', locale: :en) }

    before do
      post "/admin/users/#{impersonated_user.id}/impersonate"
      get '/en'
    end

    it 'browses as the impersonated user', :aggregate_failures do
      expect(session[:impersonated_user_id]).to eq impersonated_user.id
      expect(response.body).to include(back_to_true_account, current_user.email_address)
    end

    it 'warns in the admin area' do
      get '/en/admin/dashboard'

      expect(response.body).to include("logged in as <strong>#{impersonated_user.email_address}</strong>")
    end

    context 'when stopped' do
      before do
        post '/admin/users/stop_impersonating'
        get '/en'
      end

      it 'browses as the logged in user again', :aggregate_failures do
        expect(session[:impersonated_user_id]).to be_nil
        expect(response.body).not_to include(back_to_true_account)
      end
    end
  end

  describe 'POST /admin/users/stop_impersonating' do
    subject(:action) { post '/admin/users/stop_impersonating' }

    context 'when logged in' do
      include_context 'with user role', :super_admin
      it_behaves_like 'access granted with redirection' do
        let(:redirection_url) { admin_users_path }
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end
  end
end
