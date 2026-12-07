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

  describe 'second page of results' do
    before { create_list :merchant, 32, name: 'Monero' }

    context 'with the HTML format' do
      subject do
        get '/en/search', params: { query: 'Monero', page: 2 }
        response
      end

      it { is_expected.to have_http_status 200 }
    end

    context 'with the Turbo Stream format' do
      subject do
        get '/en/search', params: { query: 'Monero', page: 2 }, as: :turbo_stream
        response
      end

      it { is_expected.to have_http_status 200 }
    end

    context 'with the results count' do
      subject { response.parsed_body.at_css('[data-research-target="summary"]').text.squish }

      before { get '/en/search', params: { query: 'Monero', page: 2 } }

      it { is_expected.to eq '33 results' }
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
