module MerchantsGPXHelper
  MERCHANT_PARAM_PLACEHOLDER = '__merchant_param__'.freeze

  def merchant_metadata_filename(coins, category, continent, country, query)
    [
      'merchants',
      coins&.join('_'),
      category,
      continent,
      country,
      query,
      Date.current.to_s
    ].compact_blank.join('_').downcase
  end

  def merchant_metadata_title(coins, category, continent, country, query)
    [
      Merchant.model_name.human(count: 2).capitalize,
      coins.map(&:capitalize).join(', '),
      # Blank filters come from the search form, e.g. `?category=`.
      (I18n.t(category, scope: :categories) if category.present?),
      (I18n.t(continent, scope: :continents) if continent.present?),
      (CountryPresenter.new(country).label_with_flag if country.present?),
      query.presence || nil,
      "#{I18n.l(Date.current)} 🚀"
    ].compact_blank.join(' - ')
  end

  def merchant_metadata_email
    Contact.all.find(&:email?).links.first
  end

  def merchant_icon(merchant)
    icon = []
    icon << '🟠' if merchant.monero?
    icon << '🟡' if merchant.bitcoin? || merchant.lightning? || merchant.contact_less?
    icon << '🌀' if merchant.june?

    icon.join(' ')
  end

  # @param url [String] see `#merchant_page_url_builder`
  # @param category [String] see `#merchant_category_labels`
  def merchant_description(
    merchant,
    url: merchant_url(merchant),
    category: MerchantDecorator.friendly_category(merchant.category)
  )
    lines = []

    crypto_summary = []
    crypto_summary << '₿ Bitcoin' if merchant.bitcoin?
    crypto_summary << '🔒 Monero' if merchant.monero?
    crypto_summary << '🌀 June' if merchant.june?
    crypto_summary << '⚡ Lightning' if merchant.lightning? || merchant.contact_less?
    lines << crypto_summary.join(' + ') unless crypto_summary.empty?

    # Category
    lines << "🏛️ Service: #{category}" if merchant.category.present?

    # Address
    if merchant.house_number.present? || merchant.street.present?
      lines << "📍 #{merchant.house_number} #{merchant.street}".strip
    end
    lines << "🏙️ #{merchant.postcode} #{merchant.city}".strip if merchant.city.present? || merchant.postcode.present?

    # Opening hours
    lines << "🕒 #{merchant.opening_hours}" if merchant.opening_hours.present?

    # Contact info
    merchant.all_contacts.each do |contact_way, contact_value|
      icon = '🌐'
      icon = '📞' if contact_way == :phone
      icon = '✉️' if contact_way == :email

      lines << "#{icon} #{contact_value}"
    end

    # Bank-Exit merchant page URL
    lines << "🌐 #{url}"

    lines.join("\n")
  end

  # Translated categories, memoized as an export translates the same few
  # categories for thousands of merchants.
  #
  # @return [Hash{String => String}] e.g. `labels["restaurant"]`
  def merchant_category_labels
    Hash.new do |labels, category|
      labels[category] = MerchantDecorator.friendly_category(category)
    end
  end

  # Same as `merchant_url`, but the route is generated only once as the
  # router is too slow to be called for thousands of merchants.
  #
  # @return [Proc] e.g. `merchant_page_url.call(merchant)`
  def merchant_page_url_builder
    template = merchant_url(MERCHANT_PARAM_PLACEHOLDER)

    lambda do |merchant|
      template.sub(
        MERCHANT_PARAM_PLACEHOLDER, ERB::Util.url_encode(merchant.to_param)
      )
    end
  end
end
