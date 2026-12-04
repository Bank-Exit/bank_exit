require 'rails_helper'

RSpec.describe 'Merchants::Itineraries' do
  let(:merchant) { create :merchant, :with_geometry_point }

  describe 'GET /merchants/:id/itinerary/new' do
    subject! { get "/merchants/#{merchant.identifier}/itinerary/new" }

    it { expect(response).to have_http_status :redirect }
  end

  TEST_LOCALES.each do |locale|
    describe "GET /#{locale}/merchants/:id/itinerary/new" do
      subject! { get "/#{locale}/merchants/#{merchant.identifier}/itinerary/new" }

      it { expect(response).to have_http_status :ok }
    end

    describe "POST /#{locale}/commercants/:id/itinerary" do
      subject(:action) do
        post "/#{locale}/merchants/#{merchant.identifier}/itinerary",
             params: params, as: :turbo_stream
      end

      context 'when using IP location' do
        let(:params) { { itinerary: { use_my_ip: '1' } } }

        before do
          stub_osrm_success
          action
        end

        it { expect(response).to have_http_status :ok }
      end

      context 'when using input address location' do
        let(:params) { { itinerary: { my_address: 'Paris' } } }

        before do
          stub_osrm_success
          action
        end

        it { expect(response).to have_http_status :ok }
      end

      context 'when an error occured' do
        let(:params) { { itinerary: { use_my_ip: '1' } } }

        before do
          stub_osrm_failure
          action
        end

        it { expect(response).to have_http_status :ok }
      end
    end
  end

  describe 'rate limit of POST /en/merchants/:id/itinerary' do
    subject(:action) do
      post "/en/merchants/#{merchant.identifier}/itinerary",
           params: { itinerary: { my_address: 'Paris' } }, as: :turbo_stream
    end

    before do
      stub_osrm_success
      # The test cache store is a null store, so the count is stubbed.
      allow(Rails.cache).to receive(:increment).and_return(count)
      action
    end

    context 'when the limit is not reached' do
      let(:count) { 10 }

      it { expect(response).to have_http_status :ok }
    end

    context 'when the limit is reached' do
      let(:count) { 11 }

      it { expect(response).to have_http_status :too_many_requests }
    end
  end
end
