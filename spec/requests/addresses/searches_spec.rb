require 'rails_helper'
require 'geocoder/results/ban_data_gouv_fr'
require 'geocoder/results/nominatim'

RSpec.describe 'Addresses::Searches' do
  describe 'GET /addresses/search' do
    subject! { get '/addresses/search', as: :json }

    it { expect(response).to have_http_status :ok }
  end

  describe 'results of GET /addresses/search' do
    before do
      allow(Geocoder).to receive(:search).and_return(results)

      get '/addresses/search', params: { q: 'Paris', lookup: lookup }, as: :json
    end

    context 'with nominatim' do
      let(:lookup) { 'nominatim' }
      let(:results) { [instance_double(Geocoder::Result::Nominatim, display_name: 'Paris, France')] }

      it { expect(response.parsed_body).to eq [{ 'value' => 'Paris, France', 'text' => 'Paris, France' }] }
    end

    context 'with ban_data_gouv_fr' do
      let(:lookup) { 'ban_data_gouv_fr' }
      let(:results) do
        [
          instance_double(
            Geocoder::Result::BanDataGouvFr,
            data: { 'features' => [{ 'properties' => { 'label' => '1 Rue de Rivoli 75001 Paris' } }] }
          )
        ]
      end

      it do
        expect(response.parsed_body).to eq [
          { 'value' => '1 Rue de Rivoli 75001 Paris', 'text' => '1 Rue de Rivoli 75001 Paris' }
        ]
      end
    end

    context 'without result' do
      let(:lookup) { 'ban_data_gouv_fr' }
      let(:results) { [] }

      it { expect(response.parsed_body).to eq [] }
    end
  end

  describe 'lookup of GET /addresses/search' do
    subject(:action) { get '/addresses/search', params: { q: 'Paris', lookup: lookup }, as: :json }

    before { allow(Geocoder).to receive(:search).and_return([]) }

    {
      nil => :nominatim,
      'nominatim' => :nominatim,
      'ban_data_gouv_fr' => :ban_data_gouv_fr,
      'google' => :nominatim,
      'unknown' => :nominatim
    }.each do |param, expected|
      context "when lookup param is #{param.inspect}" do
        let(:lookup) { param }

        before { action }

        it "searches with #{expected}", :aggregate_failures do
          expect(response).to have_http_status :ok
          expect(Geocoder).to have_received(:search).with('Paris', lookup: expected)
        end
      end
    end
  end
end
