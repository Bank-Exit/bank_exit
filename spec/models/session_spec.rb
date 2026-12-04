require 'rails_helper'

RSpec.describe Session do
  describe '.active' do
    let(:user) { create :user }
    let!(:recent_session) { user.sessions.create!(created_at: (described_class::DURATION - 1.minute).ago) }

    before { user.sessions.create!(created_at: (described_class::DURATION + 1.minute).ago) }

    it { expect(described_class.active).to contain_exactly(recent_session) }
  end

  describe '.resume' do
    let(:user) { create :user }
    let(:session) { user.sessions.create! }

    it { expect(described_class.resume(session.id)).to eq session }
    it { expect(described_class.resume(nil)).to be_nil }

    it 'ignores an expired session' do
      session.update!(created_at: (described_class::DURATION + 1.minute).ago)
      expect(described_class.resume(session.id)).to be_nil
    end

    it 'ignores the session of a disabled user' do
      user.update_column(:enabled, false)
      expect(described_class.resume(session.id)).to be_nil
    end
  end
end
