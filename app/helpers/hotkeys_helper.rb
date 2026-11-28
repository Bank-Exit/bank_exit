module HotkeysHelper
  # Full class names are listed so that Tailwind can detect them.
  HOTKEY_SIZES = {
    'xs' => { kbd: 'kbd-xs', text: 'text-xs' },
    'sm' => { kbd: 'kbd-sm', text: 'text-sm' }
  }.freeze

  # Keys are joined with non-breaking spaces: "Ctrl + K".
  HOTKEY_SEPARATOR = ' + '.freeze

  def hotkey_label(hotkey, size: 'sm')
    sizes = HOTKEY_SIZES.fetch(size, {})

    keys = Array(hotkey).map do |key|
      tag.kbd(key.capitalize, class: class_names('kbd', sizes[:kbd]))
    end

    tag.span(
      safe_join(keys, HOTKEY_SEPARATOR),
      class: class_names(
        'shortcut-hint print:hidden hide-on-touch max-sm:hidden js-only',
        sizes[:kbd],
        sizes[:text]
      )
    )
  end
end
