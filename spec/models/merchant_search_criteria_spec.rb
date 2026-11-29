require 'rails_helper'

RSpec.describe MerchantSearchCriteria do
  describe '#initialize' do
    subject(:criteria) { described_class.new(**options) }

    context 'without options' do
      let(:options) { {} }

      it { expect(criteria.query).to be_nil }
      it { expect(criteria.coins).to eq [] }
      it { expect(criteria.with_atms).to be false }
    end

    context 'with blank values' do
      let(:options) { { query: '', country: '', coins: [''] } }

      it { expect(criteria.query).to be_nil }
      it { expect(criteria.country).to be_nil }
      it { expect(criteria.coins).to eq [] }
    end

    {
      true => true, 'true' => true, '1' => true,
      false => false, 'false' => false, '0' => false, nil => false
    }.each do |input, expected|
      context "when a flag is #{input.inspect}" do
        let(:options) { { with_atms: input } }

        it { expect(criteria.with_atms).to be expected }
      end
    end
  end

  describe '#cache_key' do
    it 'starts with the prefix invalidated by FetchMerchants' do
      expect(described_class.new.cache_key).to start_with('MERCHANTS_FILTER:')
    end

    it 'is the same for equivalent inputs' do
      expect(described_class.new(with_atms: 'false').cache_key)
        .to eq(described_class.new(with_atms: nil).cache_key)
    end

    it 'differs when ATMs are included' do
      expect(described_class.new(with_atms: true).cache_key)
        .not_to eq(described_class.new.cache_key)
    end

    it 'includes the filled criteria' do
      key = described_class.new(query: 'bread', coins: %w[monero june]).cache_key

      expect(key).to include('query=bread', 'coins=monero-june')
    end
  end

  describe '#to_h' do
    it 'matches FilterMerchants keywords' do
      expect { FilterMerchants.call(**described_class.new.to_h) }.not_to raise_error
    end
  end
end
