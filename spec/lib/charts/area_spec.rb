require 'rails_helper'

RSpec.describe Charts::Area do
  let(:area) { described_class.new(data) }
  let(:data) { { 2000 => 5, 2002 => 8, 2010 => 10 } }

  describe '#empty?' do
    subject { area.empty? }

    it { is_expected.to be false }

    context 'without data' do
      let(:data) { {} }

      it { is_expected.to be true }
    end
  end

  describe '#points' do
    subject { area.points.map { |point| point.to_h.values } }

    it { is_expected.to eq [[2000, 5, 0.0, 50.0], [2002, 8, 20.0, 20.0], [2010, 10, 100.0, 0.0]] }

    context 'with a single point' do
      let(:data) { { 2000 => 5 } }

      it { is_expected.to eq [[2000, 5, 50.0, 0.0]] }
    end
  end

  describe '#line' do
    subject { area.line }

    it { is_expected.to eq '0.0,50.0 20.0,20.0 100.0,0.0' }
  end

  describe '#polygon' do
    subject { area.polygon }

    it { is_expected.to eq '0.0,100 0.0,50.0 20.0,20.0 100.0,0.0 100.0,100' }
  end
end
