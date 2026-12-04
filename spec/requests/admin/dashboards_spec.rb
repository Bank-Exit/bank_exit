require 'rails_helper'

RSpec.describe 'Admin::Dashboards' do
  before do
    create_list :merchant, 2, bitcoin: true, monero: true
    create :merchant, country: 'FR', category: 'restaurant'
    create :merchant, country: 'FR', june: true
  end

  describe 'GET /admin/dashboard' do
    subject { get '/admin/dashboard' }

    %i[super_admin admin publisher moderator].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role
        it_behaves_like 'access granted'
      end
    end

    context 'when logged out' do
      include_context 'without login'
      it_behaves_like 'access unauthenticated'
    end

    context 'when the logged in user is disabled' do
      include_context 'with user role', :admin

      # Skips the callbacks, as for an account disabled before they existed.
      before { current_user.update_column(:enabled, false) }

      it_behaves_like 'access unauthenticated'
    end

    context 'when the session is expired' do
      include_context 'with user role', :admin

      before { current_user.sessions.update_all(created_at: (Session::DURATION + 1.minute).ago) }

      it_behaves_like 'access unauthenticated'
    end
  end

  describe 'language dropdown of the sidebar' do
    include_context 'with user role', :admin

    before { get '/admin/dashboard' }

    it 'opens upwards from the bottom of the sidebar' do
      expect(response.parsed_body.at_css('#popover-language')['class']).to include('dropdown-top')
    end
  end
end
