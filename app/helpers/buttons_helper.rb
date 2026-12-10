module ButtonsHelper
  def raw_link_to(url, label: nil, hotkey: false, **, &)
    base_link_to(
      url, label, nil, hotkey,
      **, &
    )
  end

  def back_link_to(url, label: t('back'), hotkey: 'esc', **, &)
    base_link_to(
      url, label, 'move-left', hotkey,
      class: 'btn btn-sm bg-base-300',
      **, &
    )
  end

  def add_link_to(url, label: t('add'), hotkey: false, **, &)
    base_link_to(
      url, label, 'circle-plus', hotkey,
      class: 'btn btn-sm btn-success',
      **, &
    )
  end

  def create_link_to(url, label: t('create'), hotkey: false, **options, &)
    base_link_to(
      url, label, 'circle-plus', hotkey,
      class: 'btn btn-sm btn-success',
      **options.merge(
        data: {
          turbo_method: :post,
          turbo_confirm: options[:turbo_confirm].presence || t('create_confirm')
        }
      ),
      &
    )
  end

  def show_link_to(url, label: t('see'), hotkey: false, **, &)
    base_link_to(
      url, label, 'eye', hotkey,
      class: 'btn btn-sm btn-info',
      **, &
    )
  end

  def edit_link_to(url, label: t('edit'), hotkey: false, **, &)
    base_link_to(
      url, label, 'pencil', hotkey ? 'e' : false,
      class: 'btn btn-sm btn-warning',
      **, &
    )
  end

  def update_link_to(url, label: t('update'), hotkey: false, **options, &)
    base_link_to(
      url, label, 'pencil', hotkey,
      class: 'btn btn-sm btn-success',
      **options.merge(
        data: {
          turbo_method: :patch,
          turbo_confirm: options[:turbo_confirm].presence || t('update_confirm')
        }
      ),
      &
    )
  end

  def destroy_link_to(url, label: t('destroy'), hotkey: false, **options, &)
    base_link_to(
      url, label, 'trash', hotkey,
      class: 'btn btn-sm btn-error',
      **options.merge(
        data: {
          turbo_method: :delete,
          turbo_confirm: options[:turbo_confirm].presence || t('destroy_confirm')
        }
      ),
      &
    )
  end

  private

  def build_hotkey_kbd(hotkey, **)
    return unless hotkey.is_a?(String)

    hotkeys = hotkey.split('+')
    hotkey_label(hotkeys, **).html_safe # rubocop:disable Rails/OutputSafety
  end

  def base_link_to(url, label, icon, hotkey, **options, &)
    if hotkey
      options.deep_merge!(
        data: {
          controller: 'hotkey',
          action: "keydown.#{hotkey}@document->hotkey#click"
        }
      )
    end

    kbd = build_hotkey_kbd(hotkey, **options.slice(:size))

    link_to(url, **options.slice(
      :data, :class, :id, :title, :target
    )) do
      if block_given?
        capture(&) + kbd
      else
        (icon ? lucide_icon(icon, class: 'inline-flex w-4') : '') +
          (label ? tag.span(label, class: 'truncate') : '') +
          kbd
      end
    end
  end
end
