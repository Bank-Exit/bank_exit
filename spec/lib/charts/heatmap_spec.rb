require 'rails_helper'

RSpec.describe Charts::Heatmap do
  let(:heatmap) { described_class.new(data) }

  let(:data) do
    {
      ['France', '1 Jan'] => 1,
      ['France', '2 Jan'] => 4,
      ['Spain', '1 Jan'] => 0,
      ['Spain', '2 Jan'] => 2
    }
  end

  describe '#empty?' do
    subject { heatmap.empty? }

    it { is_expected.to be false }

    context 'without data' do
      let(:data) { {} }

      it { is_expected.to be true }
    end
  end

  describe '#columns' do
    subject { heatmap.columns }

    it { is_expected.to eq ['1 Jan', '2 Jan'] }
  end

  describe '#rows' do
    subject { heatmap.rows.map { |row| [row.label, row.key, row.cells.map { |cell| [cell.value, cell.ratio] }] } }

    it { is_expected.to eq [['France', nil, [[1, 0.25], [4, 1.0]]], ['Spain', nil, [[0, 0.0], [2, 0.5]]]] }

    context 'with keys' do
      let(:data) { { ['France', '1 Jan', 'FR'] => 1, ['France', '2 Jan', 'FR'] => 2 } }

      it { is_expected.to eq [['France', 'FR', [[1, 0.5], [2, 1.0]]]] }
    end
  end
end
