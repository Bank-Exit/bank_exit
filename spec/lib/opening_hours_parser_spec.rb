require 'rails_helper'

RSpec.describe OpeningHoursParser do
  subject(:rules) { described_class.call(opening_hours) }

  context 'with ranges of days and hours' do
    let(:opening_hours) { 'Mo-We,Fr 10:00-12:00, 14:00-18:00; Sa 09:00-12:00' }

    it { expect(rules.map(&:days)).to eq [[%w[Mo We], %w[Fr]], [%w[Sa]]] }
    it { expect(rules.map(&:hours)).to eq [[%w[10:00 12:00], %w[14:00 18:00]], [%w[09:00 12:00]]] }
    it { expect(rules).to all(be_supported) }
    it { expect(rules.map(&:closed?)).to eq [false, false] }
  end

  ['Su off', 'Su closed'].each do |value|
    context "with #{value}" do
      let(:opening_hours) { value }

      it { expect(rules.first).to have_attributes(days: [%w[Su]], hours: [], closed?: true) }
    end
  end

  context 'with public holidays' do
    let(:opening_hours) { 'PH,Mo-Fr 10:00-14:00; PH off' }

    it { expect(rules.map(&:days)).to eq [[%w[Mo Fr]]] }
  end

  ['24/7', '"by appointment"', 'Mo-Fr', 'Mo-Fr 10:00+', 'Foo 10:00-12:00', 'Mo 10:00-12:00, Tu 14:00-18:00'].each do |value|
    context "with the unsupported #{value}" do
      let(:opening_hours) { value }

      it { expect(rules.first).to have_attributes(raw: value, supported?: false, closed?: false) }
    end
  end

  [nil, ''].each do |value|
    context "with #{value.inspect}" do
      let(:opening_hours) { value }

      it { is_expected.to eq [] }
    end
  end
end
