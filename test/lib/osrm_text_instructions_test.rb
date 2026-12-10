require 'test_helper'

class OSRMTextInstructionsTest < ActiveSupport::TestCase
  KNOWN_LANES = [true, true, false, false, true].map { { 'valid' => it } }.freeze
  UNKNOWN_LANES = [false, true, false, true].map { { 'valid' => it } }.freeze

  # Maneuver and way of a step => English instruction
  {
    'a modifier phrase' => [{ 'type' => 'turn', 'modifier' => 'left' }, {}, 'Turn left'],
    'a way name' => [{ 'type' => 'turn', 'modifier' => 'left' }, { 'name' => 'Main Street' },
                     'Turn left onto Main Street'],
    'destinations' => [{ 'type' => 'turn', 'modifier' => 'left' },
                       { 'name' => 'Main Street', 'destinations' => 'Paris, Lyon' }, 'Turn left towards Paris'],
    'an empty way name' => [{ 'type' => 'turn', 'modifier' => 'left' }, { 'name' => '', 'destinations' => '' },
                            'Turn left'],
    'the default phrase of the type' => [{ 'type' => 'turn', 'modifier' => 'sharp right' },
                                         { 'name' => 'Main Street' }, 'Make a sharp right onto Main Street'],
    'an optional part in the middle of the phrase' => [{ 'type' => 'end of road', 'modifier' => 'right' },
                                                       { 'name' => 'Main Street' },
                                                       'Turn right onto Main Street at the end of the road'],
    'an unknown type' => [{ 'type' => 'teleport', 'modifier' => 'right' }, {}, 'Turn right'],
    'an arrival' => [{ 'type' => 'arrive', 'modifier' => 'left' }, {},
                     'You have arrived at your destination, on the left'],
    'a roundabout exit' => [{ 'type' => 'roundabout', 'modifier' => 'right', 'exit' => 2 },
                            { 'name' => 'Main Street' },
                            'Enter the roundabout and take the second exit onto Main Street'],
    'a roundabout exit without ordinal word' => [{ 'type' => 'roundabout', 'modifier' => 'right', 'exit' => 11 },
                                                 { 'name' => 'Main Street' },
                                                 'Enter the roundabout and take the 11th exit onto Main Street'],
    'a roundabout without exit' => [{ 'type' => 'roundabout', 'modifier' => 'right', 'exit' => nil },
                                    { 'name' => 'Main Street' }, 'Enter the roundabout and exit onto Main Street'],
    'a rotary' => [{ 'type' => 'rotary', 'modifier' => 'right', 'exit' => 1 }, {},
                   'Enter the rotary and take the first exit'],
    'a rotary name' => [{ 'type' => 'rotary', 'modifier' => 'right', 'exit' => 1 },
                        { 'rotary_name' => 'Place de la Concorde' },
                        'Enter Place de la Concorde and take the first exit'],
    'a known lane diagram' => [{ 'type' => 'use lane', 'modifier' => 'left' },
                               { 'intersections' => [{ 'lanes' => KNOWN_LANES }] },
                               'Use the left or right lane to turn left'],
    'an unknown lane diagram' => [{ 'type' => 'use lane', 'modifier' => 'left' },
                                  { 'intersections' => [{ 'lanes' => UNKNOWN_LANES }] }, 'Continue straight'],
    'lanes without diagram' => [{ 'type' => 'use lane', 'modifier' => 'left' }, {}, 'Continue straight']
  }.each do |description, (maneuver, way, instruction)|
    test "should compile the instruction of #{description}" do
      assert_equal instruction, compile(:en, maneuver, way)
    end
  end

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
    test "should head #{direction} when departing with a bearing of #{bearing}" do
      assert_equal "Head #{direction}", compile(:en, { 'type' => 'depart', 'bearing_after' => bearing })
    end
  end

  {
    fr: 'Tournez légèrement à gauche sur Rue de Rivoli',
    es: 'Gire ligeramente a la izquierda hacia Rue de Rivoli',
    de: 'Leicht links abbiegen auf Rue de Rivoli',
    it: 'Gira leggermente a sinistra su Rue de Rivoli'
  }.each do |locale, instruction|
    test "should compile the instruction in #{locale}" do
      maneuver = { 'type' => 'turn', 'modifier' => 'slight left' }

      assert_equal instruction, compile(locale, maneuver, { 'name' => 'Rue de Rivoli' })
    end
  end

  test 'should place the way name in the middle of a sentence' do
    way = { 'name' => 'Hauptstraße', 'intersections' => [{ 'lanes' => [{ 'valid' => false }, { 'valid' => true }] }] }

    assert_equal 'Rechts halten, um auf Hauptstraße links abzubiegen',
                 compile(:de, { 'type' => 'use lane', 'modifier' => 'left' }, way)
  end

  (I18n.available_locales - [:en]).each do |locale|
    test "should translate every required English key in #{locale}" do
      missing_keys = translation_keys(:en, required: true) - translation_keys(locale)

      assert_empty missing_keys
    end
  end

  private

  def compile(locale, maneuver, way = {})
    I18n.with_locale(locale) { OSRMTextInstructions.compile({ 'maneuver' => maneuver }.merge(way)) }
  end

  # Keys of a locale. With `required`, without the phrases of the modifiers,
  # which fall back on the default phrase of their type.
  def translation_keys(locale, required: false)
    I18n.t(:osrm_text_instructions, locale: locale).flat_map do |group, value|
      next [group.to_s] unless value.is_a?(Hash)

      keys = required && value.key?(:default) ? value.keys & %i[default exit] : value.keys
      keys.map { "#{group}.#{it}" }
    end
  end
end
