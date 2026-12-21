class SearchesController < PublicController
  # @route GET /fr/search {locale: "fr"} (search_fr)
  # @route GET /es/search {locale: "es"} (search_es)
  # @route GET /de/search {locale: "de"} (search_de)
  # @route GET /it/search {locale: "it"} (search_it)
  # @route GET /en/search {locale: "en"} (search_en)
  # @route GET /search
  def show
    # Any query gives a new page repeating the content of other ones.
    set_meta_tags noindex: true

    @search_query = MerchantSearchQuery.new(params[:query])
    @query = @search_query.text

    if first_page?
      load_articles if @query.present?
      # The filters only apply to the merchants: without text, listing
      # every directory would hide the filtered merchants.
      load_directories if @query.present? || @search_query.filters.empty?
    end

    @pagy, merchants = pagy(filtered_merchants, limit: Merchant::PER_PAGE)
    @merchants = MerchantDecorator.wrap(merchants)
  end

  # @route GET /fr/search/filters {locale: "fr"} (filters_search_fr)
  # @route GET /es/search/filters {locale: "es"} (filters_search_es)
  # @route GET /de/search/filters {locale: "de"} (filters_search_de)
  # @route GET /it/search/filters {locale: "it"} (filters_search_it)
  # @route GET /en/search/filters {locale: "en"} (filters_search_en)
  # @route GET /search/filters
  def filters
    suggestions = Rails.cache.fetch(
      "searches/filters:locale=#{I18n.locale}",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: Merchant.cache_version
    ) do
      SearchFiltersPresenter.new.suggestions
    end

    render json: suggestions
  end

  # Opens the map with the filters of the search, sent by the Enter key. The
  # map can not select several countries, continents or categories: the
  # search page lists these merchants instead.
  #
  # @route GET /fr/search/map {locale: "fr"} (map_search_fr)
  # @route GET /es/search/map {locale: "es"} (map_search_es)
  # @route GET /de/search/map {locale: "de"} (map_search_de)
  # @route GET /it/search/map {locale: "it"} (map_search_it)
  # @route GET /en/search/map {locale: "en"} (map_search_en)
  # @route GET /search/map
  def map
    query = params[:query].to_s
    map_params = MerchantSearchQuery.new(query).map_params

    if map_params
      redirect_to maps_path(map_params)
    else
      redirect_to search_path(query: query)
    end
  end

  private

  # Only the merchants are paginated: the other results are listed on the
  # first page.
  def first_page?
    params[:page].blank? || params.expect(:page).to_i == 1
  end

  def load_articles
    tutorials = Tutorial.by_query(@query)
    @query_tutorials = TutorialDecorator.wrap(tutorials)

    blogs = Blog.by_query(@query)
    @query_blogs = BlogDecorator.wrap(blogs)

    projects = Project.by_query(@query)
    @query_projects = ProjectDecorator.wrap(projects)
  end

  def load_directories
    directories = Directories::Filter.call(query: @query).preload(:enabled_coin_wallets)
    @directories = DirectoryDecorator.wrap(directories)
  end

  def filtered_merchants
    return Merchant.none if @search_query.only_unknown_values?

    FilterMerchants.call(
      Merchant.available.with_attached_logo,
      query: @query,
      **@search_query.merchant_filters,
      with_atms: true,
      order_by_survey: true
    )
  end
end
