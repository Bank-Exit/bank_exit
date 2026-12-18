module MerchantsHelper
  include CategoryBadgesHelper

  # Lucide icon and color of each `Merchant#outdated_level`.
  OUTDATED_LEVEL_ICONS = {
    unknown: ['shield-question-mark', nil],
    soft: %w[check-check text-success-strong],
    medium: %w[triangle-alert text-warning-strong],
    hard: %w[triangle-alert text-error-strong]
  }.freeze

  # Guides of the general public for a first payment, in reading order.
  FIRST_PAYMENT_GUIDES = [
    { model: Tutorial, identifier: 'crash-course', coins: %w[bitcoin monero] },
    { model: Tutorial, identifier: 'cakewallet-monero', coins: %w[monero] },
    { model: Tutorial, identifier: 'monero-nokyc', coins: %w[monero] },
    { model: Tutorial, identifier: 'bitcoin-nokyc', coins: %w[bitcoin] },
    { model: Project, identifier: 'cheque', coins: %w[bitcoin monero june] }
  ].freeze

  # Time zones of a grouped select: the ones of the country of the merchant
  # first, then all the other ones.
  #
  # @param merchant [MerchantDecorator]
  # @return [Array<Array(String, Array<String>)>]
  def merchant_time_zone_groups(merchant)
    country_zones = country_time_zones(merchant.country)
    other_zones = TZInfo::Timezone.all_identifiers - country_zones

    groups = [
      [merchant.formatted_country(show_flag: false), country_zones],
      [t('admin.merchants.form.other_time_zones'), other_zones]
    ]

    groups.reject { |_label, zones| zones.empty? }
  end

  # @param level [Symbol] see `Merchant#outdated_level`
  # @param size [String] size classes of the icon, e.g. "w-5 h-5"
  def outdated_level_icon(level, size:)
    icon, color = OUTDATED_LEVEL_ICONS.fetch(level)

    lucide_icon(icon, class: class_names(size, color))
  end

  # @param merchant [MerchantDecorator]
  def last_survey_label(merchant)
    return t('merchants.last_survey_on.last_survey_unknown') if merchant.last_survey_on.blank?

    t('merchants.last_survey_on.last_survey_on', date: time_ago_in_words(merchant.last_survey_on))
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

  # Category of the merchant with its icon, nothing without category.
  #
  # @param merchant [MerchantDecorator]
  # @param size [Symbol] :xs, :sm or :md
  # @param color [String] daisyUI color of the badge, e.g. "badge-secondary"
  def merchant_category_badge(merchant, size: :md, color: 'badge-warning')
    return if merchant.category.blank?

    category_badge(merchant.friendly_category, size: size, color: color) do |icon_size|
      merchant_icon_svg(merchant.icon, size: icon_size, naked: true)
    end
  end

  # @param size [Symbol] :xs or :sm
  # @param color [String] daisyUI color of the badge
  # @return [ActiveSupport::SafeBuffer, nil] nil for an older merchant
  def recently_added_badge(merchant, size: :sm, color: 'badge-accent')
    return unless merchant.recently_added?

    category_badge(t('merchants.recently_added'), size: size, color: color) do |icon_size|
      lucide_icon('sparkles', class: icon_size, 'aria-hidden': true)
    end
  end

  # Lightning is paid with a Bitcoin wallet.
  #
  # @param merchant [MerchantDecorator]
  # @return [Array<Hash>] the {FIRST_PAYMENT_GUIDES} of the coins accepted by
  #   the merchant and translated in the current locale, with their `article`
  def first_payment_guides(merchant)
    coins = merchant.pretty_coins.map { it.bitcoin_ln? ? 'bitcoin' : it.identifier }
    guides = FIRST_PAYMENT_GUIDES.select { it[:coins].intersect?(coins) }

    guides_with_article = guides.map do |guide|
      article = guide[:model].find(guide[:identifier], decorate: true)
      guide.merge(article: article)
    end

    guides_with_article.reject { it[:article].missing_content_for_locale? }
  end

  def merchant_icon_svg(icon, size: 'size-5', naked: false)
    classes = [size, 'shrink-0']
    classes.push('p-2', 'rounded-full', 'bg-primary', 'text-primary-content') unless naked

    # Decorative: the pages always write the category as text.
    tag.svg(xmlns: 'http://www.w3.org/2000/svg', class: classes, aria: { hidden: true }) do
      tag.use(href: "/map/spritesheet.svg##{icon}")
    end
  end

  private

  # @param country [String, nil] ISO 3166-1 alpha-2 code
  # @return [Array<String>] empty when the country is unknown
  def country_time_zones(country)
    TZInfo::Country.get(country.to_s.upcase).zone_identifiers
  rescue TZInfo::InvalidCountryCode
    []
  end
end
