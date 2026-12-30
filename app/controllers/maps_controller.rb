class MapsController < PublicController
  include Merchandable
  include PageDisplayable

  FAQ_IDENTIFIERS = %w[
    suggest_merchant merchant_not_visible export_gpx map_vs_directory
    merchants_reliability geolocation
  ].freeze

  # Columns read by the GPX export, which skips the heavy JSON columns.
  # The localized name columns and their English fallback are added at query
  # time, see {#merchants_gpx}.
  GPX_COLUMNS = [
    :id, :identifier, :original_identifier, :category, :latitude, :longitude,
    :house_number, :street, :postcode, :city, :opening_hours,
    :phone, :email, :website,
    :bitcoin, :lightning, :contact_less, :monero, :june,
    *Merchant::SOCIAL_NETWORKS.map { :"contact_#{it}" }
  ].freeze

  # Filters sent as `1` by the checkboxes of the map.
  FLAG_FILTERS = %i[onchain_only delivery no_kyc order_by_survey open_now recently_added].freeze

  # Latest added merchants listed in the Atom feed.
  FEED_SIZE = 50

  # The GPX export is heavy to generate when not cached yet. The Atom feed,
  # light, is polled by the feed readers.
  rate_limit to: 10, within: 10.minutes, only: :export_merchants,
             by: -> { hashed_ip }, name: 'export_merchants', if: -> { request.format.gpx? }

  before_action :set_zoom, :set_latitude, :set_longitude
  before_action :redirect_to_localized_map, if: :unlocalized_map?, only: :index
  before_action :redirect_with_coordinates, if: :partial_coordinates?, only: :index
  before_action :set_page_display, only: :index

  helper_method :current_map_path, :default_map_view, :fit_map_to_location?, :with_atms?

  skip_after_action :record_page_view, only: :fetch_markers

  # @route GET /fr/map {locale: "fr"} (maps_fr)
  # @route GET /es/map {locale: "es"} (maps_es)
  # @route GET /de/map {locale: "de"} (maps_de)
  # @route GET /it/map {locale: "it"} (maps_it)
  # @route GET /en/map {locale: "en"} (maps_en)
  # @route GET /map
  # @route GET /fr/map/:zoom {locale: "fr"}
  # @route GET /es/map/:zoom {locale: "es"}
  # @route GET /de/map/:zoom {locale: "de"}
  # @route GET /it/map/:zoom {locale: "it"}
  # @route GET /en/map/:zoom {locale: "en"}
  # @route GET /map/:zoom
  # @route GET /fr/map/:zoom/:lat {locale: "fr"}
  # @route GET /es/map/:zoom/:lat {locale: "es"}
  # @route GET /de/map/:zoom/:lat {locale: "de"}
  # @route GET /it/map/:zoom/:lat {locale: "it"}
  # @route GET /en/map/:zoom/:lat {locale: "en"}
  # @route GET /map/:zoom/:lat
  # @route GET /fr/map/:zoom/:lat/:lon {locale: "fr"} (pretty_map_fr)
  # @route GET /es/map/:zoom/:lat/:lon {locale: "es"} (pretty_map_es)
  # @route GET /de/map/:zoom/:lat/:lon {locale: "de"} (pretty_map_de)
  # @route GET /it/map/:zoom/:lat/:lon {locale: "it"} (pretty_map_it)
  # @route GET /en/map/:zoom/:lat/:lon {locale: "en"} (pretty_map_en)
  # @route GET /map/:zoom/:lat/:lon
  def index
    remember_url(:map_referer_url, url_without_blank_params(request.url))
    session[:include_atms] = map_params[:include_atms] == '1' if request.format.turbo_stream?

    @pagy, page_ids = pagy(:offset, merchant_ids, limit: Merchant::PER_PAGE)

    merchants = Merchant.in_order_of(:id, page_ids).with_attached_banner.with_attached_logo
    # Only the grid shows the ratings.
    merchants = merchants.preload(:available_comments) if comments_enabled? && helpers.merchants_as_grid?
    @merchants = merchants.decorated

    @map_statistics = map_statistics
    @merchants_updated_at = MerchantSync.merchants_updated_at

    respond_to do |format|
      format.html do
        @all_coins = Coin.all

        @faqs = FAQ.find_all(FAQ_IDENTIFIERS)

        @directory_friends = DirectoryFriend.all

        set_seo
      end

      format.turbo_stream
    end
  end

  # @route GET /fr/map/fetch_markers {locale: "fr"} (map_fetch_markers_fr)
  # @route GET /es/map/fetch_markers {locale: "es"} (map_fetch_markers_es)
  # @route GET /de/map/fetch_markers {locale: "de"} (map_fetch_markers_de)
  # @route GET /it/map/fetch_markers {locale: "it"} (map_fetch_markers_it)
  # @route GET /en/map/fetch_markers {locale: "en"} (map_fetch_markers_en)
  # @route GET /map/fetch_markers
  def fetch_markers
    render json: merchants_markers
  end

  # @route GET /fr/map/merchants {locale: "fr"} (export_merchants_fr)
  # @route GET /es/map/merchants {locale: "es"} (export_merchants_es)
  # @route GET /de/map/merchants {locale: "de"} (export_merchants_de)
  # @route GET /it/map/merchants {locale: "it"} (export_merchants_it)
  # @route GET /en/map/merchants {locale: "en"} (export_merchants_en)
  # @route GET /map/merchants
  def export_merchants
    respond_to do |format|
      format.gpx do
        filename = helpers.merchant_metadata_filename(
          coins, category, continent, country, query
        )

        send_data merchants_gpx, filename: "#{filename}.gpx", type: :gpx
      end

      format.atom do
        latest_merchants = filtered_merchants.reorder(created_at: :desc).limit(FEED_SIZE)

        @merchants = latest_merchants.decorated
      end
    end
  end

  private

  # @return [Hash] see {StatisticsPresenter#map_statistics}
  def map_statistics
    include_atms = with_atms? || false

    Rails.cache.fetch(
      "maps/statistics:locale=#{I18n.locale}:with_atms=#{include_atms}",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: Merchant.cache_version
    ) do
      StatisticsPresenter.new(include_atms: include_atms).map_statistics
    end
  end

  # The generated GPX only changes with the merchants synchronization.
  #
  # @return [String]
  def merchants_gpx
    Rails.cache.fetch(
      "#{I18n.locale}:#{search_criteria.cache_key}:gpx",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: Merchant.cache_version
    ) do
      # Waypoints order does not matter, skip the useless `ORDER BY`.
      columns = [*GPX_COLUMNS, :"name_#{I18n.locale}"]
      columns << :name_en unless I18n.locale == I18n.default_locale
      @merchants = filtered_merchants.unscope(:order).select(columns)

      render_to_string(layout: false)
    end
  end

  def map_params
    @map_params ||= params.permit(
      :search, :category, :country, :continent,
      :delivery, :no_kyc, :order_by_survey, :open_now, :recently_added,
      :zoom, :lat, :lon,
      :display, :onchain_only, :include_atms, coins: []
    )
  end

  def search_filters
    {
      query: query,
      category: category,
      country: country,
      continent: continent,
      coins: coins,
      **FLAG_FILTERS.index_with { map_params[it] == '1' }
    }
  end

  def query
    @query ||= map_params[:search]
  end

  def coins
    @coins ||= map_params[:coins] || []
  end

  def category
    @category ||= map_params[:category]
  end

  def country
    @country ||= map_params[:country]
  end

  def continent
    @continent ||= map_params[:continent]
  end

  def set_zoom
    @zoom = bounded_map_value(map_params[:zoom], Setting.current.map_zoom, 2..18, integer: true)
  end

  def set_latitude
    @latitude = bounded_map_value(map_params[:lat], Setting.current.map_latitude, -90..90)
  end

  def set_longitude
    @longitude = bounded_map_value(map_params[:lon], Setting.current.map_longitude, -180..180)
  end

  def bounded_map_value(value, default, range, integer: false)
    number = integer ? Integer(value, exception: false) : Float(value, exception: false)

    number&.between?(range.begin, range.end) ? value : default
  end

  # The same map is served for any coordinates and filters: only its short
  # URL, listed in the sitemap, must be indexed.
  def set_seo
    set_meta_tags canonical: maps_url,
                  alternate: helpers.alternate_urls { |locale| maps_url(locale: locale) },
                  og: { url: maps_url },
                  twitter: { url: maps_url }
  end

  def redirect_to_localized_map
    redirect_to maps_path(locale: find_locale, params: request.query_parameters)
  end

  def redirect_with_coordinates
    redirect_to current_map_path(params: request.query_parameters)
  end

  # @return [String] the map path with the displayed coordinates
  def current_map_path(**)
    pretty_map_path(zoom: @zoom, lat: @latitude, lon: @longitude, **)
  end

  # Without coordinates, the default ones may be far from the given location.
  def fit_map_to_location?
    coordinates_params.none? && filtered_by_location?
  end

  # View of the visitors who have not chosen one in the options of the map.
  # Their position may be far from the given location.
  def default_map_view
    view = Setting.current.map_view
    return 'merchants' if view == 'visitor' && filtered_by_location?

    view
  end

  def filtered_by_location?
    country.present? || continent.present?
  end

  def unlocalized_map?
    params[:locale].blank? && coordinates_params.none?
  end

  def partial_coordinates?
    coordinates_params.any? && !coordinates_params.all?
  end

  def coordinates_params
    params.values_at(:zoom, :lat, :lon).map(&:present?)
  end

  def set_page_display
    remember_page_display(:merchants_display, map_params[:display])
  end
end
