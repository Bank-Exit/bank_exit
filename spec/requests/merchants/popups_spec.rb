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

      context 'when merchant has opening hours in its local time' do
        subject { response.parsed_body.css('dl > .tooltip').text.squish }

        let(:merchant) { create :merchant, country: 'FR', opening_hours: 'Sa 09:00-12:00; Mo-Fr 10:00-18:00' }
        let(:open_now) { I18n.t('opening_hours.open_now', locale: locale) }
        let(:disclaimer) { I18n.t('opening_hours.open_now_disclaimer', locale: locale) }

        before do
          travel_to Time.find_zone!('Europe/Paris').parse(time)
          get "/#{locale}/merchants/#{merchant.identifier}/popup"
        end

        context 'when it is currently open' do
          let(:time) { '2026-12-07 11:00' }

          it { is_expected.to include('10:00 – 18:00', open_now, disclaimer) }
          it { is_expected.not_to include('09:00 – 12:00') }
        end

        context 'when it is currently closed' do
          let(:time) { '2026-12-07 20:00' }

          it { is_expected.to be_empty }
          it { expect(response.body).to include('10:00 – 18:00') }
        end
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
