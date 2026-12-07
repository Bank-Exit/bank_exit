require 'rails_helper'

RSpec.describe Charts::Series do
  let(:series) { described_class.new(data) }
  let(:data) { [['Bar', 1], ['Cafe', 4], ['Farm', 1]] }

  describe '#empty?' do
    subject { series.empty? }

    it { is_expected.to be false }

    context 'without data' do
      let(:data) { [] }

      it { is_expected.to be true }
    end
  end

  describe '#zero?' do
    subject { series.zero? }

    it { is_expected.to be false }

    context 'with zeros only' do
      let(:data) { [['Bar', 0], ['Cafe', 0]] }

      it { is_expected.to be true }
    end

    context 'without data' do
      let(:data) { [] }

      it { is_expected.to be true }
    end
  end

  describe '#points' do
    subject { series.points.map { |point| point.to_h.values } }

    it { is_expected.to eq [['Bar', 1, 0.25, nil], ['Cafe', 4, 1.0, nil], ['Farm', 1, 0.25, nil]] }

    context 'with keys' do
      let(:data) { [['Café', 4, 'cafe'], ['Ferme', 1, 'farm']] }

      it { is_expected.to eq [['Café', 4, 1.0, 'cafe'], ['Ferme', 1, 0.25, 'farm']] }
    end

    context 'with a hash' do
      let(:data) { { 'Bar' => 2 } }

      it { is_expected.to eq [['Bar', 2, 1.0, nil]] }
    end

    context 'with the highest value of another series' do
      let(:series) { described_class.new(data, max: 8) }

      it { is_expected.to eq [['Bar', 1, 0.125, nil], ['Cafe', 4, 0.5, nil], ['Farm', 1, 0.125, nil]] }
    end

    context 'with zeros only' do
      let(:data) { [['Bar', 0]] }

      it { is_expected.to eq [['Bar', 0, 0.0, nil]] }
    end

    context 'without data' do
      let(:data) { [] }

      it { is_expected.to eq [] }
    end
  end

  describe '#ranked_points' do
    subject { series.ranked_points.map(&:label) }

    it { is_expected.to eq %w[Cafe Bar Farm] }
  end

  describe '#collapsible_points' do
    subject { series.collapsible_points(minimum).map { |points| points.map(&:label) } }

    context 'with points below the minimum' do
      let(:minimum) { 3 }

      it { is_expected.to eq [%w[Cafe], %w[Bar Farm]] }
    end

    context 'with all the points below the minimum' do
      let(:minimum) { 5 }

      it { is_expected.to eq [%w[Cafe Bar Farm], []] }
    end

    context 'without minimum' do
      let(:minimum) { nil }

      it { is_expected.to eq [%w[Cafe Bar Farm], []] }
    end
  end

  describe '#ticks' do
    subject { series.ticks.map { |tick| tick.to_h.values } }

    it { is_expected.to eq [['Bar', 1], ['Cafe', 1], ['Farm', 1]] }

    context 'with more points than ticks' do
      let(:data) { (1..7).map { |day| [day.to_s, day] } }

      it { is_expected.to eq [['1', 2], ['3', 2], ['5', 2], [nil, 1]] }
    end

    context 'without data' do
      let(:data) { [] }

      it { is_expected.to eq [] }
    end
  end
end
