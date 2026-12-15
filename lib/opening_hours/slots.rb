module OpeningHours
  # Converts opening hours in the OpenStreetMap format into the slots of the
  # week during which the place is open, so that a database can find the places
  # open at a given time.
  #
  #   OpeningHours::Slots.call('Mo-Fr 09:00-18:00')
  #   # => [[540, 1080], [1980, 2520], [3420, 3960], [4860, 5400], [6300, 6840]]
  #
  # Each slot starts and ends at a minute of the week (see {.minute_of_week}),
  # in the local time of the place; its end is excluded.
  #
  # The slots are deduced from {Checker}, to always agree with it:
  # a place is open or closed at the same minute in both.
  class Slots
    MINUTES_PER_DAY = 24 * 60
    MINUTES_PER_WEEK = 7 * MINUTES_PER_DAY
    HOUR = /\d{1,2}:\d{2}/
    # Any Monday: only the week days, hours and minutes of its week are used.
    MONDAY = Time.utc(2024, 1, 1)
    private_constant :MINUTES_PER_DAY, :MINUTES_PER_WEEK, :HOUR, :MONDAY

    # @param opening_hours [String, nil] the raw OpenStreetMap value
    # @return [Array<Array(Integer, Integer)>] empty when the place is never
    #   known to be open
    def self.call(opening_hours)
      new(opening_hours).call
    end

    # @param time [Time] local time of the place
    # @return [Integer] minutes since Monday 00:00, from 0 to 10079
    def self.minute_of_week(time)
      day = (time.wday - 1) % 7

      (day * MINUTES_PER_DAY) + (time.hour * 60) + time.min
    end

    def initialize(opening_hours)
      @opening_hours = opening_hours.to_s
    end

    def call
      boundaries = [*changing_minutes, MINUTES_PER_WEEK]
      open_ranges = boundaries.each_cons(2).select { |start, _finish| open_at?(start) }

      merge(open_ranges)
    end

    private

    attr_reader :opening_hours

    # The place can only open or close at midnight or at one of its hours, on
    # any day: the hours of a day can end the day after.
    #
    # @return [Array<Integer>] sorted minutes of the week
    def changing_minutes
      day_minutes = [0, *opening_hours.scan(HOUR).map { to_minutes(it) % MINUTES_PER_DAY }].uniq
      week_minutes = 7.times.flat_map { |day| day_minutes.map { (day * MINUTES_PER_DAY) + it } }

      week_minutes.sort
    end

    def open_at?(minute_of_week)
      local_time = MONDAY + minute_of_week.minutes

      Checker.open_rule_index(opening_hours, local_time).present?
    end

    # Joins the consecutive ranges, e.g. `[[0, 540], [540, 600]]` into `[[0, 600]]`.
    def merge(ranges)
      ranges.each_with_object([]) do |(start, finish), slots|
        if slots.last&.last == start
          slots.last[1] = finish
        else
          slots << [start, finish]
        end
      end
    end

    def to_minutes(hour)
      hours, minutes = hour.split(':').map(&:to_i)

      (hours * 60) + minutes
    end
  end
end
