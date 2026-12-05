# Turns a step of an OSRM route into a human readable instruction, in the
# current locale.
#
#   OSRMTextInstructions.compile(step) # => "Turn left onto Main Street"
#
# Phrases are in `config/locales/*/osrm_text_instructions.*.yml`. Their
# optional part between brackets is replaced by the step destination, or
# shows the step name, or is removed when the step has neither.
#
# Port of the `osrm_text_instructions` gem (MIT License, copyright (c) 2016
# Felipe Zavan).
class OSRMTextInstructions
  SCOPE = :osrm_text_instructions
  OPTIONAL_PART = /\[(.+)\]/

  # Cardinal direction by bearing in degrees. Other bearings are north.
  DIRECTIONS = {
    21..69 => :northeast,
    70..109 => :east,
    110..160 => :southeast,
    161..200 => :south,
    201..249 => :southwest,
    250..290 => :west,
    291..339 => :northwest
  }.freeze

  # @param step [Hash] step of an OSRM route leg, with string keys
  # @return [String]
  def self.compile(step)
    new(step).compile
  end

  def initialize(step)
    @step = step
    @maneuver = step.fetch('maneuver')
  end

  def compile
    I18n.interpolate(with_way(template), values).squish.upcase_first
  end

  private

  attr_reader :step, :maneuver

  # OSRM can add maneuver types without a new API version: unknown ones are
  # handled as turns.
  def type
    @type ||= begin
      type = key(maneuver.fetch('type'))

      I18n.exists?("#{SCOPE}.#{type}.default") ? type : 'turn'
    end
  end

  def modifier
    maneuver['modifier']
  end

  def exit_number
    maneuver['exit']
  end

  def template
    case type
    when 'roundabout', 'rotary' then t("#{type}.#{exit_number ? 'exit' : 'default'}")
    when 'use_lane' then lane_instruction ? phrase : t('use_lane.default')
    else phrase
    end
  end

  # Phrase of the maneuver modifier, or the default one of the type.
  def phrase
    return t("#{type}.default") unless modifier

    t("#{type}.#{key(modifier)}", default: :"#{type}.default")
  end

  def with_way(template)
    if destination
      template.sub(OPTIONAL_PART, t('destination'))
    elsif way_name
      template.sub(OPTIONAL_PART, '\1')
    else
      template.sub(OPTIONAL_PART, '')
    end
  end

  def values
    {
      destination: destination,
      way_name: way_name,
      modifier: modifier && t("modifiers.#{key(modifier)}", default: modifier),
      direction: direction,
      lane_instruction: lane_instruction,
      rotary_name: step['rotary_name'] || t('rotary_name'),
      exit: exit_number && t("ordinals.#{exit_number}", default: :'ordinals.other', number: exit_number)
    }
  end

  # Only the first destination is used.
  def destination
    step['destinations'].presence&.split(',')&.first
  end

  def way_name
    step['name'].presence
  end

  def direction
    bearing = maneuver['bearing_after']
    return unless bearing

    t("directions.#{DIRECTIONS.find { |bearings, _| bearings.cover?(bearing) }&.last || :north}")
  end

  # Instruction for the lanes of the first intersection, from their diagram
  # of valid (o) and invalid (x) groups: "oxo" is "Use the left or right
  # lane".
  def lane_instruction
    return @lane_instruction if defined?(@lane_instruction)

    lanes = step.dig('intersections', 0, 'lanes')
    diagram = lanes&.map { |lane| lane['valid'] ? 'o' : 'x' }&.join&.squeeze

    @lane_instruction = diagram && t("lanes.#{diagram}", default: '').presence
  end

  # "sharp left" is the `sharp_left` key.
  def key(value)
    value.to_s.tr(' ', '_')
  end

  def t(key, **)
    I18n.t(key, scope: SCOPE, **)
  end
end
