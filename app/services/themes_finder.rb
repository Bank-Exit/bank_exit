class ThemesFinder < ApplicationService
  # Christmas time spans the new year: from December 10th to January 10th.
  CHRISTMAS_START = '12-10'.freeze
  CHRISTMAS_END = '01-10'.freeze

  attr_reader :date

  def initialize(date = Date.current)
    @date = date.strftime('%m-%d')
  end

  def call
    {
      light: Setting::LIGHT_THEME_NAME,
      dark: Setting::DARK_THEME_NAME
    }
  end

  def christmas_time?
    return false if FeatureFlag.disabled?(:snowflakes)

    date >= CHRISTMAS_START || date <= CHRISTMAS_END
  end
end
