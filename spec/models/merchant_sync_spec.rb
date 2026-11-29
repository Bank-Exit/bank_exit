require 'rails_helper'

RSpec.describe MerchantSync do
  describe '.by_query' do
    subject { described_class.by_query(query) }

    let!(:added) { create :merchant_sync, payload_added_merchants: [{ name: 'Boulangerie Dupont' }] }
    let!(:updated) { create :merchant_sync, payload_updated_merchants: [{ id: 'node/1234' }] }

    before do
      create :merchant_sync, payload_countries: { name: 'Boulangerie' }
    end

    context 'when query matches a merchant name, whatever the case' do
      let(:query) { 'boulangerie' }

      it { is_expected.to contain_exactly(added) }
    end

    context 'when query matches an OSM id' do
      let(:query) { 'node/1234' }

      it { is_expected.to contain_exactly(updated) }
    end

    context 'when query contains LIKE wildcards' do
      let(:query) { '%' }

      it { is_expected.to be_empty }
    end
  end
end
