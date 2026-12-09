require 'rails_helper'

RSpec.describe Merchants::AssignCountry do
  describe '#call' do
    subject(:call) { described_class.call }

    # Geocoder lookups are stubbed, they need no delay.
    before { stub_const("#{described_class}::LOOKUP_DELAY", 0) }

    context 'when merchant has already a country' do
      let!(:merchant) do
        create :merchant, latitude: 1.1,
                          longitude: 2.2,
                          country: 'CH',
                          continent_code: 'EU'
      end

      before { call }

      it { expect(merchant.reload.country).to eq 'CH' }
      it { expect(merchant.reload.continent_code).to eq 'EU' }
    end

    context 'when merchant does not have a country' do
      let!(:merchant) do
        model = build :merchant, trait, country: nil
        model.save(validate: false)
        model
      end

      let(:trait) { :with_latlon }

      before do
        freeze_time

        call
      end

      context 'when merchant has a France lat/lon' do
        it { expect(merchant.reload.country).to eq 'FR' }
        it { expect(merchant.reload.continent_code).to eq 'EU' }
      end

      context 'when merchant has a French Polynesia lat/lon' do
        let(:trait) { :french_polynesia }

        it { expect(merchant.reload.country).to eq 'PF' }
        it { expect(merchant.reload.continent_code).to eq 'OC' }
      end

      context 'when merchant has a Guadeloupe lat/lon' do
        let(:trait) { :guadeloupe }

        it { expect(merchant.reload.country).to eq 'GP' }
        it { expect(merchant.reload.continent_code).to eq 'NA' }
      end

      context 'when merchant has a Martinique lat/lon' do
        let(:trait) { :martinique }

        it { expect(merchant.reload.country).to eq 'MQ' }
        it { expect(merchant.reload.continent_code).to eq 'NA' }
      end

      context 'when merchant has a Reunion lat/lon' do
        let(:trait) { :reunion }

        it { expect(merchant.reload.country).to eq 'RE' }
        it { expect(merchant.reload.continent_code).to eq 'AF' }
      end

      context 'when merchant has a Mayotte lat/lon' do
        let(:trait) { :mayotte }

        it { expect(merchant.reload.country).to eq 'YT' }
        it { expect(merchant.reload.continent_code).to eq 'AF' }
      end

      context 'when merchant has a ISO3166-2-lvl8 BQ-BO' do
        let(:trait) { :bonaire_na }

        it { expect(merchant.reload.country).to eq 'BQ' }
        it { expect(merchant.reload.continent_code).to eq 'NA' }
      end

      context 'when merchant has a ISO3166-2-lvl8 GB-SWK' do
        let(:trait) { :greater_london_eu }

        it { expect(merchant.reload.country).to eq 'GB' }
        it { expect(merchant.reload.continent_code).to eq 'EU' }
      end

      {
        aruba: 'AW',
        curacao: 'CW',
        sint_maarten: 'SX'
      }.each do |territory, country_code|
        context "when merchant has a #{territory.to_s.humanize} lat/lon" do
          let(:trait) { territory }

          it { expect(merchant.reload.country).to eq country_code }
          it { expect(merchant.reload.continent_code).to eq 'NA' }
        end
      end

      context 'when merchant lat/lon is not in a country' do
        let(:trait) { :atlantic_ocean }

        it { expect(merchant.reload.country).to be_nil }
      end
    end
  end
end
