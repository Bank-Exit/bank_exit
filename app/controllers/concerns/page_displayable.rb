# Remembers in session how a listing page is displayed (grid or
# table), ignoring unknown display modes.
module PageDisplayable
  extend ActiveSupport::Concern

  DISPLAY_MODES = %w[grid table].freeze

  private

  # @param session_key [Symbol] where the display mode is stored
  # @param display [String, nil] the requested display mode
  # @return [String] the display mode to use
  def remember_page_display(session_key, display)
    session[session_key] = display.presence_in(DISPLAY_MODES) ||
                           session[session_key].presence_in(DISPLAY_MODES) ||
                           DISPLAY_MODES.first
  end
end
