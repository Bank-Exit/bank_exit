require 'rails_helper'

RSpec.describe Questions::BuildServices do
  describe '#call' do
    subject(:services) { described_class.call(level).map(&:last) }

    context 'when the level is :zero_knowledge' do
      let(:level) { 'zero_knowledge' }

      it { is_expected.to eq(%i[debank privacy anonymous inflation messaging social_network help accounting]) }
    end

    context 'when the level is :beginner' do
      let(:level) { 'beginner' }

      it { is_expected.to eq(%i[debank privacy anonymous inflation messaging social_network help accounting]) }
    end

    context 'when the level is :intermediate' do
      let(:level) { 'intermediate' }

      it { is_expected.to eq(%i[buy_btc buy_xmr convert spend kitty accounting]) }
    end

    context 'when the level is :expert' do
      let(:level) { 'expert' }

      it { is_expected.to eq(%i[buy_no_kyc node tor_ipfs]) }
    end

    context 'when the level is unknown' do
      let(:level) { 'fake' }

      it { is_expected.to be_empty }
    end

    context 'when the level is missing' do
      let(:level) { nil }

      it { is_expected.to be_empty }
    end

    it 'translates the service labels' do
      labels = I18n.with_locale(:en) { described_class.call('expert').map(&:first) }

      expect(labels).to eq(I18n.t(%i[buy_no_kyc node tor_ipfs], scope: %i[questions fetch_services], locale: :en))
    end
  end
end
