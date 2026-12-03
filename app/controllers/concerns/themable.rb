module Themable
  extend ActiveSupport::Concern

  included do
    before_action :set_theme_finder
  end

  private

  def set_theme_finder
    @themes_finder = ThemesFinder.new(christmas: christmas_forced?)
    @themes = @themes_finder.call
  end

  # Previews the Christmas time with `?christmas=true` in the URL.
  def christmas_forced?
    params[:christmas] == 'true'
  end
end
