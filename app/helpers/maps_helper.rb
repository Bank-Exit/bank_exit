module MapsHelper
  LEAFLET_STYLESHEETS = [
    'https://cdn.jsdelivr.net/npm/leaflet@2.0.0-beta.6/dist/leaflet.css',
    'https://cdn.jsdelivr.net/npm/leaflet.markercluster@2.0.0-beta.1/dist/MarkerCluster.Default.css'
  ].freeze

  # Filters which change the merchants of the Atom feed. The other params
  # (page, display, sort, open now...) would only add noise to its URL.
  MERCHANTS_FEED_TEXT_FILTERS = %w[search category country continent].freeze
  MERCHANTS_FEED_FLAG_FILTERS = %w[onchain_only delivery no_kyc].freeze

  # Before the application styles, which override them in `components/map.css`.
  def map_stylesheet_tags
    stylesheet_link_tag(*LEAFLET_STYLESHEETS)
  end

  def map_css_height
    'md:h-[calc(100dvh-64px)]'
  end

  def map_enabled_disabled_collection_values_for_select
    [
      [t('enabled'), true],
      [t('disabled'), false]
    ]
  end

  def map_attribution_html
    logo = image_tag('monero-map-logo.png', class: 'inline w-7 py-1', width: 28, height: 28, alt: 'Monero map logo')

    "#{logo} #{URI(root_url).host}"
  end

  def embed_map_attribution_html
    link_to map_attribution_html, root_url, title: I18n.t('seo.default.title')
  end

  # @param name [Symbol, String]
  # @return [String, nil] value of a filter of the map, nil when blank or
  #   `all` (kept for old URLs), which do not filter
  def map_filter_param(name)
    value = params[name]
    value if value.present? && value != 'all'
  end

  # Filters of the map given to the Atom feed of its merchants, without the
  # ones which do not filter.
  #
  # @return [Hash{String => String, Array<String>}]
  def merchants_feed_params
    texts = MERCHANTS_FEED_TEXT_FILTERS.index_with { map_filter_param(it) }

    flags = MERCHANTS_FEED_FLAG_FILTERS.select { params[it] == '1' }
    flags << 'include_atms' if with_atms?

    { **texts, 'coins' => selected_map_coins.presence, **flags.index_with('1') }.compact
  end

  def merchants_as_table?
    session[:merchants_display] == 'table'
  end

  def merchants_as_grid?
    session[:merchants_display] == 'grid'
  end

  def include_atms?
    params[:include_atms] == '1' || session[:include_atms]
  end

  # @return [Array<String>] known coins the map is filtered by
  def selected_map_coins
    Setting::MERCHANTS_FILTER_COINS.map(&:to_s) & Array(params[:coins])
  end

  # Other active filters of the map, to keep when the coins change.
  def hidden_coins_filter_params
    filters = params.slice(
      :search, :country, :continent, :category,
      :delivery, :order_by_survey, :onchain_only, :no_kyc, :open_now,
      :recently_added
    ).to_unsafe_h.compact_blank

    # Remembered in session, but reset by a search without this param.
    filters[:include_atms] = '1' if include_atms?
    filters
  end

  def map_merchants_filters_count
    options = %i[onchain_only delivery order_by_survey open_now recently_added]
    options_count = options.count { |key| params[key].present? }

    count = main_map_merchants_filters_count + options_count
    count += 1 if include_atms?
    count
  end

  def main_map_merchants_filters_count
    search_filters = %i[search country continent category]
    payment_filters = %i[coins no_kyc]

    search_filters.count { |key| map_filter_param(key) } +
      payment_filters.count { |key| params[key].present? }
  end
end
