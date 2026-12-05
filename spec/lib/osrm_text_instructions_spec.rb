require 'rails_helper'

RSpec.describe OSRMTextInstructions do
  describe '.compile' do
    subject { I18n.with_locale(locale) { described_class.compile(step) } }

    let(:locale) { :en }
    let(:step) { { 'maneuver' => maneuver }.merge(way) }
    let(:way) { {} }

    context 'with a modifier phrase' do
      let(:maneuver) { { 'type' => 'turn', 'modifier' => 'left' } }

      it { is_expected.to eq 'Turn left' }

      context 'with a way name' do
        let(:way) { { 'name' => 'Main Street' } }

        it { is_expected.to eq 'Turn left onto Main Street' }
      end

      context 'with destinations' do
        let(:way) { { 'name' => 'Main Street', 'destinations' => 'Paris, Lyon' } }

        it { is_expected.to eq 'Turn left towards Paris' }
      end

      context 'with an empty way name' do
        let(:way) { { 'name' => '', 'destinations' => '' } }

        it { is_expected.to eq 'Turn left' }
      end
    end

    context 'with the default phrase of the type' do
      let(:maneuver) { { 'type' => 'turn', 'modifier' => 'sharp right' } }
      let(:way) { { 'name' => 'Main Street' } }

      it { is_expected.to eq 'Make a sharp right onto Main Street' }
    end

    context 'with an optional part in the middle of the phrase' do
      let(:maneuver) { { 'type' => 'end of road', 'modifier' => 'right' } }
      let(:way) { { 'name' => 'Main Street' } }

      it { is_expected.to eq 'Turn right onto Main Street at the end of the road' }
    end

    context 'with an unknown type' do
      let(:maneuver) { { 'type' => 'teleport', 'modifier' => 'right' } }

      it { is_expected.to eq 'Turn right' }
    end

    context 'when departing' do
      {
        0 => 'north',
        45 => 'northeast',
        90 => 'east',
        135 => 'southeast',
        180 => 'south',
        225 => 'southwest',
        270 => 'west',
        315 => 'northwest',
        350 => 'north'
      }.each do |bearing, direction|
        context "with a bearing of #{bearing}" do
          let(:maneuver) { { 'type' => 'depart', 'bearing_after' => bearing } }

          it { is_expected.to eq "Head #{direction}" }
        end
      end
    end

    context 'when arriving' do
      let(:maneuver) { { 'type' => 'arrive', 'modifier' => 'left' } }

      it { is_expected.to eq 'You have arrived at your destination, on the left' }
    end

    context 'with a roundabout' do
      let(:maneuver) { { 'type' => 'roundabout', 'modifier' => 'right', 'exit' => exit_number } }
      let(:way) { { 'name' => 'Main Street' } }

      context 'with an exit' do
        let(:exit_number) { 2 }

        it { is_expected.to eq 'Enter the roundabout and take the second exit onto Main Street' }
      end

      context 'with an exit without ordinal word' do
        let(:exit_number) { 11 }

        it { is_expected.to eq 'Enter the roundabout and take the 11th exit onto Main Street' }
      end

      context 'without exit' do
        let(:exit_number) { nil }

        it { is_expected.to eq 'Enter the roundabout and exit onto Main Street' }
      end
    end

    context 'with a rotary' do
      let(:maneuver) { { 'type' => 'rotary', 'modifier' => 'right', 'exit' => 1 } }

      it { is_expected.to eq 'Enter the rotary and take the first exit' }

      context 'with a rotary name' do
        let(:way) { { 'rotary_name' => 'Place de la Concorde' } }

        it { is_expected.to eq 'Enter Place de la Concorde and take the first exit' }
      end
    end

    context 'with lanes' do
      let(:maneuver) { { 'type' => 'use lane', 'modifier' => 'left' } }
      let(:way) { { 'intersections' => [{ 'lanes' => lanes }] } }

      context 'with a known lane diagram' do
        let(:lanes) { [true, true, false, false, true].map { |valid| { 'valid' => valid } } }

        it { is_expected.to eq 'Use the left or right lane to turn left' }
      end

      context 'with an unknown lane diagram' do
        let(:lanes) { [false, true, false, true].map { |valid| { 'valid' => valid } } }

        it { is_expected.to eq 'Continue straight' }
      end

      context 'without lanes' do
        let(:way) { {} }

        it { is_expected.to eq 'Continue straight' }
      end
    end

    context 'with another locale' do
      let(:way) { { 'name' => 'Rue de Rivoli' } }

      {
        fr: 'Tournez légèrement à gauche sur Rue de Rivoli',
        es: 'Gire ligeramente a la izquierda hacia Rue de Rivoli',
        de: 'Leicht links abbiegen auf Rue de Rivoli',
        it: 'Gira leggermente a sinistra su Rue de Rivoli'
      }.each do |other_locale, instruction|
        context "when locale is #{other_locale}" do
          let(:locale) { other_locale }
          let(:maneuver) { { 'type' => 'turn', 'modifier' => 'slight left' } }

          it { is_expected.to eq instruction }
        end
      end

      context 'with a phrase in the middle of the sentence' do
        let(:locale) { :de }
        let(:maneuver) { { 'type' => 'use lane', 'modifier' => 'left' } }
        let(:way) { { 'name' => 'Hauptstraße', 'intersections' => [{ 'lanes' => [{ 'valid' => false }, { 'valid' => true }] }] } }

        it { is_expected.to eq 'Rechts halten, um auf Hauptstraße links abzubiegen' }
      end
    end

    describe 'translations' do
      # Keys of a locale. With `required`, without the phrases of the
      # modifiers, which fall back on the default phrase of their type.
      def translation_keys(locale, required: false)
        I18n.t(:osrm_text_instructions, locale: locale).flat_map do |group, value|
          next [group.to_s] unless value.is_a?(Hash)

          keys = required && value.key?(:default) ? value.keys & %i[default exit] : value.keys
          keys.map { |key| "#{group}.#{key}" }
        end
      end

      (I18n.available_locales - [:en]).each do |other_locale|
        it "has every required English key in #{other_locale}" do
          expect(translation_keys(other_locale)).to include(*translation_keys(:en, required: true))
        end
      end
    end
  end
end
