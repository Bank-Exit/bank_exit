require 'rails_helper'

RSpec.describe MerchantsGPXHelper do
  describe '#merchant_icon' do
    subject { helper.merchant_icon(merchant) }

    context 'when merchant is :monero' do
      let(:merchant) { build :merchant, :monero }

      it { is_expected.to eq '🟠' }
    end

    context 'when merchant is :bitcoin' do
      let(:merchant) { build :merchant, :bitcoin }

      it { is_expected.to eq '🟡' }
    end

    context 'when merchant is :june' do
      let(:merchant) { build :merchant, :june }

      it { is_expected.to eq '🌀' }
    end

    context 'when merchant is :bitcoin, :lightning, :monero and :june' do
      let(:merchant) { build :merchant, :bitcoin, :lightning, :monero, :june }

      it { is_expected.to eq '🟠 🟡 🌀' }
    end
  end

  describe '#merchant_description' do
    subject { helper.merchant_description(merchant) }

    let(:merchant) do
      build :merchant, :bitcoin, :lightning, :monero, :june, :with_all_contacts
    end

    it { is_expected.to include 'https://francelibre.tv' }
  end

  describe '#merchant_metadata_title' do
    subject(:title) { helper.merchant_metadata_title([], '', '', '', '') }

    before { travel_to Date.new(2025, 8, 31) }

    it 'ignores the blank filters' do
      expect(title).to eq 'Merchants - 2025-08-31 🚀'
    end
  end

  describe '#merchant_page_url_builder' do
    subject { helper.merchant_page_url_builder.call(merchant) }

    let(:merchant) { build :merchant, identifier: 'node123', slug: 'my-shop' }

    it { is_expected.to eq helper.merchant_url(merchant) }
  end

  describe '#merchant_category_labels' do
    subject(:labels) { helper.merchant_category_labels }

    it { expect(labels['restaurant']).to eq 'Restaurant' }
    it { expect(labels[nil]).to eq I18n.t('unknown') }
  end
end
