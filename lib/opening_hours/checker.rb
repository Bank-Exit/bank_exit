module OpeningHours
  # Finds the rule which makes a place open at a given time, from its opening
  # hours in the OpenStreetMap format parsed by {Parser}.
  #
  #   opening_hours = 'Mo-Fr 10:00-18:00; Sa 10:00-12:00'
  #
  #   OpeningHours::Checker.open_rule_index(opening_hours, Time.new(2026, 12, 12, 11, 0))
  #   # => 1
  #   OpeningHours::Checker.open_rule_index(opening_hours, Time.new(2026, 12, 12, 13, 0))
  #   # => nil
  #
  # The time must be local to the place: only its week day, hour and minute are
  # used. Public holidays are ignored.
  #
  # A place is never considered open from hours without a known end, such as
  # `Sa 10:00+`, from a rule without hours, such as `Sa "by appointment"`, or
  # from an unsupported rule. When the days of this unsupported rule are known
  # (e.g. `Sa 10:00+ "on weekends"`), the other days are still checked.
  # Otherwise (e.g. `Dec off`), it could apply to any day, so the place is never
  # considered open.
  class Checker
    DAYS = %w[Mo Tu We Th Fr Sa Su].freeze
    MINUTES_PER_DAY = 24 * 60
    ALWAYS_OPEN = '24/7'.freeze

    # Days followed by unsupported hours and/or a comment only,
    # e.g. `Sa 10:00+ "on weekends"` or `Sa, Su 10:00-18:00+`.
    DAY_RANGE = /(?:#{DAYS.join('|')})(?:-(?:#{DAYS.join('|')}))?/
    UNSUPPORTED_RULE = /\A(?<days>#{DAY_RANGE}(?:, #{DAY_RANGE})*) [\d:+\-, ]*(?:"[^"]*")?\z/
    private_constant :DAYS, :MINUTES_PER_DAY, :ALWAYS_OPEN, :DAY_RANGE, :UNSUPPORTED_RULE

    # @param opening_hours [String, nil] the raw OpenStreetMap value
    # @param local_time [Time] current time at the place
    # @return [Integer, nil] index of the rule in the result of
    #   {Parser.call}, `nil` when the place is closed or unknown
    def self.open_rule_index(opening_hours, local_time)
      new(opening_hours, local_time).open_rule_index
    end

    # A place is closed when the rules of its day explicitly close it, e.g.
    # `Su off`, and it is not still open from the hours of the day before.
    #
    # @param opening_hours [String, nil] the raw OpenStreetMap value
    # @param local_time [Time] current time at the place
    # @return [Integer, nil] index of the rule in the result of
    #   {Parser.call}, `nil` when the place is open or unknown
    def self.closed_rule_index(opening_hours, local_time)
      new(opening_hours, local_time).closed_rule_index
    end

    def initialize(opening_hours, local_time)
      @rules = Parser.call(opening_hours)
      @day = (local_time.wday - 1) % DAYS.size
      @minutes = (local_time.hour * 60) + local_time.min
    end

    def open_rule_index
      return 0 if rules.map(&:raw) == [ALWAYS_OPEN]
      return unless rules.all? { days_of(it).any? }

      # The hours of the day before can end after midnight.
      find_index(day, minutes) ||
        find_index((day - 1) % DAYS.size, minutes + MINUTES_PER_DAY)
    end

    def closed_rule_index
      return if open_rule_index
      return unless rules.all? { days_of(it).any? }

      indexes = day_rule_indexes(day)

      indexes.first if indexes.any? && indexes.all? { rules[it].closed? }
    end

    private

    attr_reader :rules, :day, :minutes

    # @param minutes [Integer] minutes since the beginning of the given day
    def find_index(day, minutes)
      day_rule_indexes(day).find { open_at?(rules[it], minutes) }
    end

    # @return [Array<Integer>] indexes of the rules which apply on the day
    def day_rule_indexes(day)
      indexes = rules.each_index.select { applies_on?(rules[it], day) }
      # On OpenStreetMap, the last rule of a day overrides the previous ones,
      # except the additional rules which only add hours to them.
      first = indexes.rindex { overrides?(rules[it]) } || 0

      indexes[first..]
    end

    # A closed additional rule (e.g. `We off` in "Mo-Fr 09:00-18:00, We off")
    # also overrides the previous ones, to never wrongly consider a place open.
    def overrides?(rule)
      !rule.additional || rule.closed?
    end

    def open_at?(rule, minutes)
      rule.hours.any? do |range|
        opening, closing = range.map { to_minutes(it) }
        next if closing.nil?

        closing += MINUTES_PER_DAY if closing <= opening

        minutes >= opening && minutes < closing
      end
    end

    # @return [Array<Array<String>>] see {Parser::Rule}, empty when
    #   the days of an unsupported rule are unknown
    def days_of(rule)
      return rule.days if rule.supported?

      days = rule.raw[UNSUPPORTED_RULE, :days].to_s

      days.split(', ').map { it.split('-') }
    end

    def applies_on?(rule, day)
      days_of(rule).any? do |range|
        first, last = range.values_at(0, -1).map { DAYS.index(it) }

        # The modulo handles the ranges over two weeks, e.g. "Sa-Mo".
        (day - first) % DAYS.size <= (last - first) % DAYS.size
      end
    end

    def to_minutes(hour)
      hours, minutes = hour.split(':').map(&:to_i)

      (hours * 60) + minutes
    end
  end
end
