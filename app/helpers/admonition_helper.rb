# Admonitions: discreet notes attached to a content (outdated tutorial,
# missing translation, unverified merchant, ...), rendered by
# `application/_admonition` and `Markdown::PostProcessor`. The style is
# owned by `components/admonition.css`, which deduces the colors from the
# type class given here.
module AdmonitionHelper
  # Lucide icon of each type.
  ADMONITION_ICONS = {
    'info' => 'info',
    'success' => 'circle-check',
    'warning' => 'triangle-alert',
    'error' => 'circle-alert'
  }.freeze

  # @param type [String, Symbol] :info, :success, :warning or :error
  # @return [String] Lucide icon name of the admonition type
  def admonition_icon(type)
    ADMONITION_ICONS.fetch(admonition_type(type))
  end

  # CSS classes of an admonition: the hook class of the type, whose colors
  # are deduced by the stylesheet.
  #
  # @param type [String, Symbol] :info, :success, :warning or :error
  # @return [String]
  def admonition_classes(type)
    "admonition admonition-#{admonition_type(type)}"
  end

  # Warnings and errors are announced to screen readers, the other types
  # are simple notes.
  #
  # @param type [String, Symbol] :info, :success, :warning or :error
  # @return [String] ARIA role of the admonition type
  def admonition_role(type)
    %w[warning error].include?(admonition_type(type)) ? 'alert' : 'note'
  end

  # Renders an admonition, like `render_modal` renders a modal: the block
  # is the content of the note. See `application/_admonition` for the
  # locals (`type:`, `icon:`, `id:`, `klass:`).
  def render_admonition(**, &)
    render('application/admonition', **, &)
  end

  private

  # @param type [String, Symbol] :info, :success, :warning or :error
  # @return [String] the normalized type, 'info' when unknown
  def admonition_type(type)
    type = type.to_s

    ADMONITION_ICONS.key?(type) ? type : 'info'
  end
end
