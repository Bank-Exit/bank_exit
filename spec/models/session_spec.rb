require 'rails_helper'

RSpec.describe Session do
  describe '.active' do
    let(:user) { create :user }
    let!(:recent_session) { user.sessions.create!(created_at: (described_class::DURATION - 1.minute).ago) }

    before { user.sessions.create!(created_at: (described_class::DURATION + 1.minute).ago) }

    it { expect(described_class.active).to contain_exactly(recent_session) }
  end
end
