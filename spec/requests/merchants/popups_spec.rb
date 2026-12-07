require 'rails_helper'

RSpec.describe 'Merchants::Popups' do
  let(:merchant) { create :merchant }
  let(:invalid_merchant_id) { 'fakeID' }

  describe 'GET /merchants/:id/popup' do
    subject! { get "/merchants/#{merchant.identifier}/popup" }

    it { expect(response).to have_http_status :redirect }
  end

  TEST_LOCALES.each do |locale|
    describe "GET /#{locale}/merchants/:id/popup" do
      context 'when merchant exists' do
        subject! { get "/#{locale}/merchants/#{merchant.identifier}/popup" }

        it { expect(response).to have_http_status :ok }
      end

      context 'when merchant has a logo, a banner and opening hours' do
        subject! { get "/#{locale}/merchants/#{merchant.identifier}/popup" }

        let(:merchant) do
          create :merchant, :with_logo, :with_banner,
                 opening_hours: 'Mo-Fr 10:00-12:00,14:00-18:00; Su off'
        end

        it { expect(response).to have_http_status :ok }
        it { expect(response.body).to include('object-cover', "Logo for #{merchant.name}", '14:00 – 18:00') }
      end

      context 'when merchant has comments' do
        subject! { get "/#{locale}/merchants/#{merchant.identifier}/popup" }

        let(:merchant) { create(:comment).commentable }

        it { expect(response).to have_http_status :ok }
        it { expect(response.body).to include('4/5') }
      end

      context 'when merchant does not exist' do
        subject! { get "/#{locale}/merchants/#{invalid_merchant_id}/popup" }

        it { expect(response).to have_http_status :not_found }
      end
    end
  end
end
