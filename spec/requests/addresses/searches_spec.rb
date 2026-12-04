require 'rails_helper'

RSpec.describe 'Addresses::Searches' do
  describe 'GET /addresses/search' do
    subject! { get '/addresses/search', as: :json }

    it { expect(response).to have_http_status :ok }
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
