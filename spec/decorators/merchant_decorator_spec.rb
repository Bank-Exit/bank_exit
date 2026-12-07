require 'rails_helper'

RSpec.describe MerchantDecorator do
  let(:decorator) { merchant.decorate }

  describe '#address_lines' do
    subject { decorator.address_lines(**options) }

    let(:options) { {} }

    let(:merchant) do
      build(
        :merchant,
        house_number: '12',
        street: 'Rue Exemple',
        postcode: '75000',
        city: 'Paris',
        country: 'fr'
      )
    end

    context 'with default options' do
      it { is_expected.to eq(['12 Rue Exemple', '75000 Paris', '🇫🇷 France']) }
    end

    context 'with multiline disabled' do
      let(:options) { { multiline: false } }

      it { is_expected.to eq(['12 Rue Exemple 75000 Paris', '🇫🇷 France']) }
    end

    context 'without country' do
      let(:options) { { show_country: false } }

      it { is_expected.to eq(['12 Rue Exemple', '75000 Paris']) }
    end

    context 'with multiline disabled and without country' do
      let(:options) do
        {
          multiline: false,
          show_country: false
        }
      end

      it { is_expected.to eq(['12 Rue Exemple 75000 Paris']) }
    end

    context 'with incomplete address data' do
      let(:merchant) do
        build(
          :merchant,
          house_number: nil,
          street: 'Rue Exemple',
          postcode: nil,
          city: 'Paris',
          country: 'fr'
        )
      end

      it { is_expected.to eq(['Rue Exemple', 'Paris', '🇫🇷 France']) }
    end

    context 'with only country data' do
      let(:merchant) do
        build(
          :merchant,
          house_number: nil,
          street: nil,
          postcode: nil,
          city: nil,
          country: 'fr'
        )
      end

      it { is_expected.to eq(['🇫🇷 France']) }
    end
  end

  describe '#formatted_country' do
    let(:merchant) do
      build(
        :merchant,
        house_number: '12',
        street: 'Rue Exemple',
        postcode: '75000',
        city: 'Paris',
        country: 'fr'
      )
    end

    context 'with default options' do
      subject { decorator.formatted_country }

      it { is_expected.to eq('🇫🇷 France') }
    end

    context 'when label is disabled' do
      subject { decorator.formatted_country(show_label: false) }

      it { is_expected.to eq('🇫🇷') }
    end

    context 'when flag is disabled' do
      subject { decorator.formatted_country(show_flag: false) }

      it { is_expected.to eq('France') }
    end
  end

  describe '#open_schedule_index' do
    subject { decorator.open_schedule_index }

    let(:merchant) { build :merchant, country: country, opening_hours: 'Mo-Su 09:00-18:00' }

    # [UTC time, country, expected]
    [
      ['2026-12-07 08:30', 'FR', 0],
      ['2026-12-07 08:30', 'fr', 0],
      ['2026-12-07 08:30', 'GB', nil],
      ['2026-12-07 08:30', 'JP', 0],
      ['2026-12-07 15:00', 'FR', 0],
      ['2026-12-07 15:00', 'RE', nil],
      ['2026-12-07 15:00', 'JP', nil],
      # Daylight saving time
      ['2026-12-07 07:30', 'FR', nil],
      ['2026-07-06 07:30', 'FR', 0],
      # Open in some of the time zones, then in all of them
      ['2026-12-07 15:00', 'US', nil],
      ['2026-12-07 08:30', 'ES', nil],
      ['2026-12-07 12:00', 'ES', 0],
      # Unknown countries
      ['2026-12-07 12:00', nil, nil],
      ['2026-12-07 12:00', 'France', nil]
    ].each do |time, country_code, expected|
      context "when country is #{country_code.inspect} on #{time} UTC" do
        let(:country) { country_code }

        before { travel_to Time.find_zone!('UTC').parse(time) }

        it { is_expected.to eq expected }
      end
    end
  end

  describe '#might_be_outdated?' do
    subject { decorator.might_be_outdated? }

    let(:merchant) { create :merchant, last_survey_on: last_survey_on }

    context 'when #last_survey_on is not defined' do
      let(:last_survey_on) { nil }

      it { is_expected.to be false }
    end

    context 'when #last_survey_on is less than 3 years ago' do
      let(:last_survey_on) { 1.year.ago }

      it { is_expected.to be false }
    end

    context 'when #last_survey_on is more than 3 years ago' do
      let(:last_survey_on) { 5.years.ago }

      it { is_expected.to be true }
    end
  end

  describe '#outdated_level' do
    subject { decorator.outdated_level }

    let(:merchant) { create :merchant, last_survey_on: last_survey_on }

    context 'when #last_survey_on is not defined' do
      let(:last_survey_on) { nil }

      it { is_expected.to eq :unknown }
    end

    context 'when #last_survey_on is between 0 and 2 years ago' do
      let(:last_survey_on) { 1.year.ago }

      it { is_expected.to eq :soft }
    end

    context 'when #last_survey_on is exactly 2 years ago' do
      let(:last_survey_on) { 2.years.ago.to_date }

      it { is_expected.to eq :soft }
    end

    context 'when #last_survey_on is between 2 and 3 years ago' do
      let(:last_survey_on) { 30.months.ago }

      it { is_expected.to eq :medium }
    end

    context 'when #last_survey_on is more than 3 years ago' do
      let(:last_survey_on) { 5.years.ago }

      it { is_expected.to eq :hard }
    end
  end

  describe '#ticker_coins' do
    subject { decorator.ticker_coins }

    let(:merchant) { build :merchant, coins: coins }

    context 'when merchant accepts Bitcoin and Monero' do
      let(:coins) { %w[bitcoin monero] }

      it { is_expected.to eq %w[BTC XMR] }
    end

    context 'when merchant accepts Lightning with and without contact' do
      let(:coins) { %w[lightning lightning_contactless] }

      it { is_expected.to eq %w[BTC-LN] }
    end

    context 'when merchant accepts silver and gold' do
      let(:coins) { %w[silver gold] }

      it { is_expected.to eq %w[XAG XAU] }
    end

    context 'when merchant accepts an unknown coin' do
      let(:coins) { %w[june foobar] }

      it { is_expected.to eq %w[G1] }
    end
  end

  context 'when merchant only has a Nostr contact' do
    let(:merchant) { build :merchant, contact_nostr: 'https://njump.to/npub1foobar' }

    describe '#social_networks?' do
      it { expect(decorator.social_networks?).to be true }
    end

    describe '#all_links' do
      it { expect(decorator.all_links).to include('https://njump.to/npub1foobar') }
    end
  end
end
