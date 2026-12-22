# Translates the opening hours parsed by {OpeningHours::Parser}, with the days
# and the hours of each rule apart to display them in separate columns.
#
# @example
#   OpeningHoursPresenter.new('Mo,Th 10:00-12:00,14:00-18:00; Su off').schedule
#   #=> [["Monday, thursday", ["10:00 – 12:00", "14:00 – 18:00"]], ["Sunday", ["Closed"]]]
class OpeningHoursPresenter
  BY_APPOINTMENT = 'by appointment'.freeze
  private_constant :BY_APPOINTMENT

  # @param opening_hours [String, nil] the raw OpenStreetMap value
  def initialize(opening_hours)
    @rules = OpeningHours::Parser.call(opening_hours)
  end

  # @return [Array<Array(String, Array<String>)>] label and hours of each
  #   rule. An unsupported rule (e.g. "24/7") is its own label, without hours.
  def schedule
    rules.map { [label(it), hours(it)] }
  end

  private

  attr_reader :rules

  def label(rule)
    return translate_comment(rule.raw) unless rule.supported?

    rule.days.map do |range|
      range.map { |day| I18n.t(day.downcase) }.join(' – ')
    end.join(', ').upcase_first
  end

  def hours(rule)
    return [translate_comment(rule.comment)] if rule.comment
    return [I18n.t('opening_hours.closed')] if rule.closed?

    rule.hours.map { format_range(it) }
  end

  # @param range [Array<String>] opening and closing hours, or only the
  #   opening one when the closing one is unknown
  def format_range(range)
    return I18n.t('opening_hours.from', hour: range.first) if range.one?

    range.join(' – ')
  end

  # @param comment [String] e.g. `by appointment` or `"by appointment"`,
  #   displayed as is when it has no translation
  def translate_comment(comment)
    comment.delete('"').casecmp?(BY_APPOINTMENT) ? I18n.t('opening_hours.by_appointment') : comment
  end
end
