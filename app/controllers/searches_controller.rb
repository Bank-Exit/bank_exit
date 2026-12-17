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

    if params[:page].blank? || params.expect(:page).to_i == 1
      if @query.present?
        tutorials = Tutorial.by_query(@query)
        @query_tutorials = TutorialDecorator.wrap(tutorials)

        blogs = Blog.by_query(@query)
        @query_blogs = BlogDecorator.wrap(blogs)

        projects = Project.by_query(@query)
        @query_projects = ProjectDecorator.wrap(projects)
      end

      # The filters only apply to the merchants: without text, listing
      # every directory would hide the filtered merchants.
      if @query.present? || @search_query.filters.empty?
        directories = Directories::Filter.call(query: @query).preload(:enabled_coin_wallets)
        @directories = DirectoryDecorator.wrap(directories)
      end
    end

    @pagy, merchants = pagy(filtered_merchants, limit: 32)
    @merchants = MerchantDecorator.wrap(merchants)
  end

  private

  def filtered_merchants
    return Merchant.none if @search_query.only_unknown_coins?

    FilterMerchants.call(
      Merchant.available.with_attached_logo,
      query: @query,
      **@search_query.filters,
      with_atms: true,
      order_by_survey: true
    )
  end
end
