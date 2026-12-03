require 'rails_helper'

RSpec.describe Questions::BuildResponse do
  describe '#call' do
    subject(:response) { described_class.call('company', level, service) }

    let(:level) { 'intermediate' }

    context 'when a tutorial covers the service' do
      let(:service) { 'buy_btc' }

      it { is_expected.to eq(tutorial: 'bitcoin-nokyc') }
    end

    context 'when no tutorial covers the service' do
      let(:service) { 'convert' }

      it { is_expected.to eq({}) }
    end

    context 'when the service is missing' do
      let(:service) { nil }

      it { is_expected.to eq(redirect: :root) }
    end

    context 'when the level is missing' do
      let(:level) { nil }
      let(:service) { 'buy_btc' }

      it { is_expected.to eq(redirect: :root) }
    end
  end
end
