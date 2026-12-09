require 'rails_helper'

RSpec.describe MerchantSync do
  describe '[broadcasts]' do
    I18n.available_locales.each do |locale|
      context "with the #{locale} admin stream" do
        let(:stream) { "admin:merchant_syncs:#{locale}" }

        it 'broadcasts the stats, the new row and the empty row removal on creation' do
          expect { create :merchant_sync }.to have_broadcasted_to(stream).exactly(3)
        end

        it 'broadcasts the stats, the row and the steps row removal when the status changes' do
          merchant_sync = create :merchant_sync

          expect { merchant_sync.update!(status: :success) }.to have_broadcasted_to(stream).exactly(3)
        end

        it 'does not broadcast other changes' do
          merchant_sync = create :merchant_sync

          expect { merchant_sync.update!(notes: 'Notes') }.not_to have_broadcasted_to(stream)
        end
      end
    end
  end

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
