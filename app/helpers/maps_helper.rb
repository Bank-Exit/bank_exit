module MapsHelper
  LEAFLET_STYLESHEETS = [
    'https://unpkg.com/leaflet@2.0.0-beta.6/dist/leaflet.css',
    'https://cdn.jsdelivr.net/npm/leaflet.markercluster@2.0.0-beta.1/dist/MarkerCluster.Default.css'
  ].freeze

  # Filters which change the merchants of the Atom feed. The other params
  # (page, display, sort, open now...) would only add noise to its URL.
  MERCHANTS_FEED_TEXT_FILTERS = %w[search category country continent].freeze
  MERCHANTS_FEED_FLAG_FILTERS = %w[onchain_only delivery no_kyc].freeze

  # Before the application styles, which override them in `plugins/leaflet.css`.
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

  # Filters of the map given to the Atom feed of its merchants, without the
  # blank ones nor `all` (kept for old URLs), which do not filter.
  #
  # @return [Hash{String => String, Array<String>}]
  def merchants_feed_params
    texts = params.slice(*MERCHANTS_FEED_TEXT_FILTERS).to_unsafe_h
    texts = texts.reject { |_name, value| value.blank? || value == 'all' }

    flags = MERCHANTS_FEED_FLAG_FILTERS.select { params[it] == '1' }
    flags << 'include_atms' if params[:include_atms] == '1' || include_atms?

    { **texts, 'coins' => selected_map_coins.presence, **flags.index_with('1') }.compact
  end

  def merchants_as_table?
    session[:merchants_display] == 'table'
  end

  def merchants_as_grid?
    session[:merchants_display] == 'grid'
  end

  def include_atms?
    session[:include_atms]
  end

  def map_merchants_filters_count
    count = main_map_merchants_filters_count
    count += 1 if include_atms?

    %i[onchain_only delivery order_by_survey open_now recently_added].each do |p|
      count += 1 if params[p].present?
    end

    count
  end

  def main_map_merchants_filters_count
    count = 0

    %i[search country continent category coins no_kyc].each do |p|
      count += 1 if params[p].present?
    end

    count
  end
end
