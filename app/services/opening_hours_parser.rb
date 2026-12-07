# Formats the opening hours of OpenStreetMap, with the days and the hours of
# each rule apart to display them in separate columns.
#
# @example
#   OpeningHoursParser.call('Mo,Th 10:00-12:00,14:00-18:00; Su off')
#   #=> [["Monday, thursday", ["10:00 – 12:00", "14:00 – 18:00"]], ["Sunday", ["Closed"]]]
class OpeningHoursParser < ApplicationService
  BY_APPOINTMENT = '"by appointment"'.freeze
  HOURS_RANGE_REGEX = /\A\d{1,2}:\d{2}-\d{1,2}:\d{2}\z/
  private_constant :BY_APPOINTMENT, :HOURS_RANGE_REGEX

  attr_reader :opening_hours

  # @param opening_hours [String] the raw string value
  # @example Mo-Fr 07:00-21:30; Sa-Su 09:00-22:00
  def initialize(opening_hours)
    @opening_hours = opening_hours
  end

  # @return [Array<Array(String, Array<String>)>] label and hours of each
  #   rule. An unsupported rule (e.g. "24/7") is its own label, without hours.
  def call
    return [[I18n.t('opening_hours.by_appointment'), []]] if opening_hours == BY_APPOINTMENT

    cleaned_opening_hours.split(';').map { parse_rule(it) }
  end

  private

  def parse_rule(rule)
    raw_days, raw_hours, *others = rule.split
    raise ArgumentError, "Unsupported rule: #{rule}" if raw_hours.nil? || others.any?

    [format_days(raw_days), format_hours(raw_hours)]
  rescue ArgumentError # Includes `I18n::MissingTranslationData`
    [rule.gsub(',', ', '), []]
  end

  # @param raw_days [String] e.g. "Mo-Fr" or "Mo,Th"
  # @raise [I18n::MissingTranslationData] for an unknown day
  def format_days(raw_days)
    raw_days.split(',').map do |range|
      range.split('-').map { I18n.t(it.downcase, raise: true) }.join(' – ')
    end.join(', ').upcase_first
  end

  # @param raw_hours [String] e.g. "10:00-14:00,15:00-19:00" or "off"
  def format_hours(raw_hours)
    return [I18n.t('opening_hours.closed')] if raw_hours == 'off'

    raw_hours.split(',').map do |range|
      raise ArgumentError, "Unsupported hours: #{range}" unless range.match?(HOURS_RANGE_REGEX)

      range.sub('-', ' – ')
    end
  end

  # Remove and clean value
  def cleaned_opening_hours
    opening_hours
      .gsub('; PH off', '')
      .gsub('PH,', '')
      .gsub('; ', ';')
      .gsub(' ;', ';')
      .gsub(', ', ',')
  end
end
