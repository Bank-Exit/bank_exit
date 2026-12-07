require 'rails_helper'

RSpec.describe OpeningHoursPresenter do
  subject { described_class.new(opening_hours).schedule }

  describe 'with english locale' do
    around do |example|
      I18n.with_locale(:en) do
        example.run
      end
    end

    context 'when by_appointment' do
      let(:opening_hours) { '"by appointment"' }

      it { is_expected.to eq [['By appointment', []]] }
    end

    context 'with multiples rules' do
      let(:opening_hours) { 'Mo-Fr 07:00-21:30; Sa-Su 09:00-22:00' }

      it { is_expected.to eq [['Monday – friday', ['07:00 – 21:30']], ['Saturday – sunday', ['09:00 – 22:00']]] }
    end

    context 'with one day' do
      let(:opening_hours) { 'Tu 12:00-17:00' }

      it { is_expected.to eq [['Tuesday', ['12:00 – 17:00']]] }
    end

    context 'with multiple hours range' do
      let(:opening_hours) { 'Th-Fr 00:00-01:00, 10:30-23:59; Sa 00:00-01:00' }

      it { is_expected.to eq [['Thursday – friday', ['00:00 – 01:00', '10:30 – 23:59']], ['Saturday', ['00:00 – 01:00']]] }
    end

    context 'with public holidays' do
      let(:opening_hours) { 'PH,Mo-Fr 10:00-14:00,15:00-19:00; PH off' }

      it { is_expected.to eq [['Monday – friday', ['10:00 – 14:00', '15:00 – 19:00']]] }
    end

    context 'with a list of days and a closed day' do
      let(:opening_hours) { 'Mo,Th 10:00-18:00; Su off' }

      it { is_expected.to eq [['Monday, thursday', ['10:00 – 18:00']], ['Sunday', ['Closed']]] }
    end
  end

  describe 'with french locale' do
    around do |example|
      I18n.with_locale(:fr) do
        example.run
      end
    end

    context 'when by_appointment' do
      let(:opening_hours) { '"by appointment"' }

      it { is_expected.to eq [['Sur rendez-vous', []]] }
    end

    context 'with multiples rules' do
      let(:opening_hours) { 'Mo-Fr 07:00-21:30; Sa-Su 09:00-22:00' }

      it { is_expected.to eq [['Lundi – vendredi', ['07:00 – 21:30']], ['Samedi – dimanche', ['09:00 – 22:00']]] }
    end

    context 'with one day' do
      let(:opening_hours) { 'Tu 12:00-17:00' }

      it { is_expected.to eq [['Mardi', ['12:00 – 17:00']]] }
    end

    context 'with multiple hours range' do
      let(:opening_hours) { 'Th-Fr 00:00-01:00, 10:30-23:59; Sa 00:00-01:00' }

      it { is_expected.to eq [['Jeudi – vendredi', ['00:00 – 01:00', '10:30 – 23:59']], ['Samedi', ['00:00 – 01:00']]] }
    end

    context 'with public holidays' do
      let(:opening_hours) { 'PH,Mo-Fr 10:00-14:00,15:00-19:00; PH off' }

      it { is_expected.to eq [['Lundi – vendredi', ['10:00 – 14:00', '15:00 – 19:00']]] }
    end

    context 'with a list of days and a closed day' do
      let(:opening_hours) { 'Mo,Th 10:00-18:00; Su off' }

      it { is_expected.to eq [['Lundi, jeudi', ['10:00 – 18:00']], ['Dimanche', ['Fermé']]] }
    end
  end

  describe 'with unsupported rules' do
    ['24/7', 'Mo-Fr', 'Mo-Fr 10:00+', 'Foo 10:00-12:00', 'Mo 10:00-12:00, Tu 14:00-18:00'].each do |value|
      context "when #{value}" do
        let(:opening_hours) { value }

        it { is_expected.to eq [[value, []]] }
      end
    end

    context 'when only one rule is unsupported' do
      let(:opening_hours) { 'Mo 10:00-12:00; Tu 10:00+' }

      around do |example|
        I18n.with_locale(:en) do
          example.run
        end
      end

      it { is_expected.to eq [['Monday', ['10:00 – 12:00']], ['Tu 10:00+', []]] }
    end
  end
end
