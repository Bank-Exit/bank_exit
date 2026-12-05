require 'rails_helper'

RSpec.describe 'Searches' do
  before do
    create :directory, name: 'Monero'
    create :merchant, name: 'Monero'
  end

  TEST_LOCALES.each do |locale|
    describe "GET /#{locale}/search" do
      subject(:action) do
        get "/#{locale}/search", params: { query: 'Monero' }
      end

      before { action }

      it { expect(response).to have_http_status :ok }
    end

    describe "GET /#{locale}/search.turbo_stream" do
      subject(:action) do
        get "/#{locale}/search",
            params: { query: 'Monero' },
            as: :turbo_stream
      end

      before { action }

      it { expect(response).to have_http_status :ok }
    end
  end

  describe 'results count for screen readers' do
    subject(:summary) { response.parsed_body.at_css('[data-research-target="summary"]')&.text&.squish }

    before { get '/en/search', params: { query: query }.compact }

    context 'when the query matches results' do
      let(:query) { 'Monero' }

      it { is_expected.to match(/\A\d+ results\z/) }
    end

    context 'when the query matches nothing' do
      let(:query) { 'zzz-no-result-zzz' }

      it { is_expected.to eq('No results') }
    end

    context 'when there is no query' do
      let(:query) { nil }

      it { is_expected.to be_nil }
    end
  end
end
