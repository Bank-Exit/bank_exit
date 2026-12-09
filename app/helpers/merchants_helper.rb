module MerchantsHelper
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

    tag.svg(xmlns: 'http://www.w3.org/2000/svg', class: classes) do
      tag.use(href: "/map/spritesheet.svg##{icon}")
    end
  end
end
