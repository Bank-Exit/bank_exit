require 'rails_helper'

RSpec.describe DeliveryZonesHelper do
  describe '#formatted_geocoder_location' do
    subject { I18n.with_locale(:en) { helper.formatted_geocoder_location(geocoder) } }

    before { helper.extend(AddressesHelper) }

    # Geocoder results define their attributes lazily, so use a value
    # object with the same interface instead of a verified double.
    let(:geocoder) do
      Data.define(:city, :region, :country_code, :data).new(
        city: city,
        region: region,
        country_code: country_code,
        data: { 'continentCode' => 'EU' }
      )
    end
    let(:city) { 'Lyon' }
    let(:region) { 'ARA' }
    let(:country_code) { 'FR' }

    context 'with a French location' do
      it { is_expected.to eq 'Lyon, Auvergne-Rhône-Alpes, 🇫🇷 France, Europe' }
    end

    context 'with a foreign location' do
      let(:city) { 'Berlin' }
      let(:region) { 'Berlin' }
      let(:country_code) { 'DE' }

      it { is_expected.to eq 'Berlin, Berlin, 🇩🇪 Germany, Europe' }
    end

    context 'without city' do
      let(:city) { nil }

      it { is_expected.to eq 'Auvergne-Rhône-Alpes, 🇫🇷 France, Europe' }
    end
  end
end
