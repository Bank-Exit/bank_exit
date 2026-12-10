module MerchantsHelper
  # Lucide icon and color of each `Merchant#outdated_level`.
  OUTDATED_LEVEL_ICONS = {
    unknown: ['shield-question-mark', nil],
    soft: %w[check-check text-success-strong],
    medium: %w[triangle-alert text-warning-strong],
    hard: %w[triangle-alert text-error-strong]
  }.freeze

  # @param level [Symbol] see `Merchant#outdated_level`
  # @param size [String] size classes of the icon, e.g. "w-5 h-5"
  def outdated_level_icon(level, size:)
    icon, color = OUTDATED_LEVEL_ICONS.fetch(level)

    lucide_icon(icon, class: class_names(size, color))
  end

  def merchant_categories_select_helper
    # Some categories are defined with different key but
    # translation is the same (alias). To avoid duplicated
    # results on select input, we skip already displayed values.
    categories = I18n.t('categories').to_a.uniq(&:last)

    categories << [:other, I18n.t('simple_form.labels.category.other')]
    categories.map(&:reverse)
  end

  def merchant_continents_select_helper
    I18n.t('continents').invert
  end

  def merchant_icon_svg(icon, size: 'size-5', naked: false)
    classes = [size, 'shrink-0']
    classes.push('p-2', 'rounded-full', 'bg-primary', 'text-primary-content') unless naked

    # Decorative: the pages always write the category as text.
    tag.svg(xmlns: 'http://www.w3.org/2000/svg', class: classes, aria: { hidden: true }) do
      tag.use(href: "/map/spritesheet.svg##{icon}")
    end
  end
end
