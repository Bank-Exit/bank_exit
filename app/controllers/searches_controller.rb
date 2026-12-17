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

    if params[:page].blank? || params.expect(:page).to_i == 1
      if query.present?
        tutorials = Tutorial.by_query(query)
        @query_tutorials = TutorialDecorator.wrap(tutorials)

        blogs = Blog.by_query(query)
        @query_blogs = BlogDecorator.wrap(blogs)

        projects = Project.by_query(query)
        @query_projects = ProjectDecorator.wrap(projects)
      end

      directories = Directories::Filter.call(query: query).preload(:enabled_coin_wallets)
      @directories = DirectoryDecorator.wrap(directories)
    end

    merchants = Merchant.available.by_query(query).with_attached_logo.order(last_survey_on: :desc)
    @pagy, merchants = pagy(merchants, limit: 32)
    @merchants = MerchantDecorator.wrap(merchants)
  end

  private

  def query
    @query ||= params[:query]
  end
end
