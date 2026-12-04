require 'rails_helper'

RSpec.describe User do
  describe 'password_challenge validation' do
    subject(:user) { create :user, password: 'password' }

    it { is_expected.to allow_value(nil, 'password').for(:password_challenge) }
    it { is_expected.not_to allow_values('', 'wrong password').for(:password_challenge) }
  end

  describe 'sessions revocation' do
    let(:user) { create :user }
    let!(:current_session) { user.sessions.create! }
    let!(:other_session) { user.sessions.create! }

    before { Current.session = current_session }

    context 'when the user is disabled' do
      subject(:action) { user.update!(enabled: false) }

      it { expect { action }.to change(user.sessions, :count).from(2).to(0) }
    end

    context 'when the password changes' do
      subject(:action) { user.update!(password: 'new password', password_confirmation: 'new password') }

      it 'destroys the other sessions only', :aggregate_failures do
        action
        expect(user.sessions.reload).to contain_exactly(current_session)
        expect(Session.exists?(other_session.id)).to be false
      end
    end

    context 'when the password changes without a current session' do
      subject(:action) { user.update!(password: 'new password', password_confirmation: 'new password') }

      before { Current.session = nil }

      it { expect { action }.to change(user.sessions, :count).from(2).to(0) }
    end

    context 'when another attribute changes' do
      subject(:action) { user.update!(email_address: 'new@demo.test') }

      it { expect { action }.not_to change(user.sessions, :count) }
    end
  end
end
