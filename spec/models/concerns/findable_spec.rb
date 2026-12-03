require 'rails_helper'

RSpec.describe Findable do
  describe '.by_query' do
    subject(:identifiers) { I18n.with_locale(:en) { Tutorial.by_query(query).map(&:identifier) } }

    context 'when the query matches a title' do
      let(:query) { 'company accountings' }

      it { is_expected.to include('accounting') }
    end

    context 'when the query only matches a content' do
      let(:query) { 'spreadsheet' }

      it { is_expected.to include('accounting') }
    end

    context 'when the query matches nothing' do
      let(:query) { 'zzz-no-article-zzz' }

      it { is_expected.to be_empty }
    end

    context 'when searching again' do
      let(:renderer) { ApplicationController.renderer }

      before do
        I18n.with_locale(:en) { Tutorial.by_query('warm up the cache') }
        allow(renderer).to receive(:render).and_call_original
        I18n.with_locale(:en) { Tutorial.by_query('spreadsheet') }
      end

      it 'does not render the articles again' do
        expect(renderer).not_to have_received(:render)
      end
    end
  end
end
