require 'rails_helper'

RSpec.describe ApplicationDecorator do
  describe '#updated?' do
    subject { described_class.new(merchant).updated? }

    let(:created_at) { Time.zone.local(2025, 1, 1, 12, 0, 0) }
    let(:merchant) { build :merchant, created_at: created_at, updated_at: updated_at }

    context 'when timestamps only differ by less than a second' do
      let(:updated_at) { created_at + 0.5.seconds }

      it { is_expected.to be false }
    end

    context 'when the record has been updated later' do
      let(:updated_at) { created_at + 1.minute }

      it { is_expected.to be true }
    end
  end
end
