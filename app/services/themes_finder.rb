class ThemesFinder < ApplicationService
  # Christmas time spans the new year: from December 10th to January 10th.
  CHRISTMAS_START = '12-10'.freeze
  CHRISTMAS_END = '01-10'.freeze

  attr_reader :date

  # @param date [Date] day to check the Christmas time against
  # @param christmas [Boolean] forces the Christmas time, e.g. from the URL
  def initialize(date = Date.current, christmas: false)
    @date = date.strftime('%m-%d')
    @christmas = christmas
  end

  def call
    {
      light: Setting::LIGHT_THEME_NAME,
      dark: Setting::DARK_THEME_NAME
    }
  end

  # The forced Christmas time wins over the feature flag and the date.
  def christmas_time?
    return true if @christmas
    return false if FeatureFlag.disabled?(:snowflakes)

    date >= CHRISTMAS_START || date <= CHRISTMAS_END
  end
end
