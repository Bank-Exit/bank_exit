module OpeningHours
  # Parses the most common opening hours of the OpenStreetMap format, see
  # https://wiki.openstreetmap.org/wiki/Key:opening_hours. Plain Ruby, without
  # any translation: the display is up to the caller.
  #
  #   rules = OpeningHours::Parser.call('Mo-Fr 10:00-12:00,14:00-18:00, Sa 10:00-12:00; Su off; 24/7')
  #
  #   rules[0].days        # => [["Mo", "Fr"]]
  #   rules[0].hours       # => [["10:00", "12:00"], ["14:00", "18:00"]]
  #   rules[1].additional  # => true
  #   rules[2].closed?     # => true
  #   rules[3].supported?  # => false
  #   rules[3].raw         # => "24/7"
  #
  # Public holidays (`PH`) are ignored when they are next to other days.
  class Parser
    # - raw:        text of the rule, to display the unsupported ones
    # - days:       single days (`["Mo"]`) and ranges of days (`["Mo", "Fr"]`)
    # - hours:      ranges of hours (`["10:00", "12:00"]`) and opening hours
    #               without a known end (`["10:00"]` for `10:00+`), empty when
    #               closed
    # - comment:    text between quotes instead of the hours, e.g.
    #               "by appointment" in `Sa "by appointment"`, `nil` otherwise
    # - additional: whether the rule follows a `,` instead of a `;`: it adds
    #               its hours to the previous rules instead of overriding them
    Rule = Data.define(:raw, :days, :hours, :comment, :additional) do
      def supported?
        days.any?
      end

      def closed?
        supported? && hours.empty? && comment.nil?
      end
    end

    DAY = /(?:Mo|Tu|We|Th|Fr|Sa|Su)/
    DAYS = /#{DAY}(?:-#{DAY})?/
    HOUR = /\d{1,2}:\d{2}/
    HOURS = /#{HOUR}(?:-#{HOUR}|\+)/
    RULE = /
      \A(?<days>#{DAYS}(?:,#{DAYS})*)\s
      (?:off|closed|(?<hours>#{HOURS}(?:,#{HOURS})*)|"(?<comment>[^"]+)")\z
    /x
    # A `,` between the end of a rule and the days of the next one, e.g. in
    # "Mo-Fr 09:00-12:00, Sa 14:00-16:00".
    ADDITIONAL_RULE_SEPARATOR = /(?<=\d|\+|off|closed|"),(?=#{DAY})/
    private_constant :DAY, :DAYS, :HOUR, :HOURS, :RULE, :ADDITIONAL_RULE_SEPARATOR

    # @param opening_hours [String, nil] e.g. "Mo-Fr 07:00-21:30; Sa-Su 09:00-22:00"
    # @return [Array<Rule>]
    def self.call(opening_hours)
      new(opening_hours).call
    end

    def initialize(opening_hours)
      @opening_hours = opening_hours.to_s
    end

    def call
      cleaned_opening_hours.split(';').flat_map do |rules|
        rules.split(ADDITIONAL_RULE_SEPARATOR).map.with_index do |rule, index|
          parse_rule(rule.split.join(' '), additional: index.positive?)
        end
      end
    end

    private

    def parse_rule(rule, additional:)
      match = RULE.match(rule)

      Rule.new(
        raw: rule.gsub(',', ', '),
        days: split_ranges(match && match[:days]),
        hours: split_ranges(match && match[:hours]),
        comment: match && match[:comment],
        additional:
      )
    end

    # @param ranges [String, nil] e.g. "Mo-We,Fr" or "10:00-12:00,14:00+"
    def split_ranges(ranges)
      ranges.to_s.split(',').map { it.delete_suffix('+').split('-') }
    end

    def cleaned_opening_hours
      @opening_hours
        .gsub(/\A\s*PH off\s*[;,]?\s*/, '')
        .gsub(/[;,]\s*PH off/, '')
        .gsub(/PH,\s*/, '')
        .gsub(/,\s+/, ',')
    end
  end
end
