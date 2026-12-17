module MapsHelper
  LEAFLET_STYLESHEETS = [
    'https://unpkg.com/leaflet@2.0.0-beta.6/dist/leaflet.css',
    'https://cdn.jsdelivr.net/npm/leaflet.markercluster@2.0.0-beta.1/dist/MarkerCluster.Default.css'
  ].freeze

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
