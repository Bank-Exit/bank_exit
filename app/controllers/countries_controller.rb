class CountriesController < PublicController
  MERCHANTS_PER_PAGE = 100
  NEIGHBOR_COUNTRIES_COUNT = 12

  # Coins counted on a country page, with their `Merchant` scope.
  COIN_SCOPES = {
    'bitcoin' => :bitcoin_onchain,
    'bitcoin-lightning-network' => :lightning,
    'monero' => :monero,
    'june' => :june
  }.freeze

  before_action :set_country, only: :show

  add_breadcrumb proc { I18n.t('application.header.home') }, :root_path
  add_breadcrumb proc { I18n.t('countries.index.title') }, :countries_path

  # @route GET /fr/countries {locale: "fr"} (countries_fr)
  # @route GET /es/countries {locale: "es"} (countries_es)
  # @route GET /de/countries {locale: "de"} (countries_de)
  # @route GET /it/countries {locale: "it"} (countries_it)
  # @route GET /en/countries {locale: "en"} (countries_en)
  # @route GET /countries
  def index
    countries_by_continent = Merchant.count_by_country.group_by { |country, _count| COUNTRY_TO_CONTINENT[country] }

    # The continents with the most merchants first, the countries without
    # continent last.
    sorted_continents = countries_by_continent.sort_by do |continent, countries|
      [continent ? 0 : 1, -countries.sum { |_country, count| count }]
    end

    @countries_by_continent = sorted_continents.to_h.transform_values do |countries|
      countries.sort_by { |country, _count| CountryPresenter.new(country).name }
    end
  end

  # @route GET /fr/countries/:id {locale: "fr"} (country_fr)
  # @route GET /es/countries/:id {locale: "es"} (country_es)
  # @route GET /de/countries/:id {locale: "de"} (country_de)
  # @route GET /it/countries/:id {locale: "it"} (country_it)
  # @route GET /en/countries/:id {locale: "en"} (country_en)
  # @route GET /countries/:id
  def show
    merchants = Merchant.available.by_country(@country_code)
    raise ActiveRecord::RecordNotFound if merchants.none?

    @coins_count = coins_count(merchants)
    @pagy, page_merchants = pagy(:offset, merchants.order(:"name_#{I18n.locale}"), limit: MERCHANTS_PER_PAGE)
    @merchants = page_merchants.decorated

    @neighbor_countries = neighbor_countries

    add_breadcrumb @country.name

    set_meta_tags title: t('.heading', country: @country.name),
                  description: t('.meta_description', country: @country.name, count: @pagy.count),
                  noindex: Merchant.countries_with_page.exclude?(@country_code)
  end

  private

  # @return [Hash{String => Integer}] the merchants count of each accepted coin
  def coins_count(merchants)
    coins_count = COIN_SCOPES.transform_values { merchants.public_send(it).count }

    coins_count.select { |_coin, count| count.positive? }
  end

  # @return [Array<String>] the other countries of the continent with a page,
  #   the ones with the most merchants first
  def neighbor_countries
    continent = COUNTRY_TO_CONTINENT[@country_code]
    countries = Merchant.countries_with_page.select { COUNTRY_TO_CONTINENT[it] == continent } - [@country_code]

    countries.sort_by { -Merchant.count_by_country[it] }.first(NEIGHBOR_COUNTRIES_COUNT)
  end

  def set_country
    @country_code = params.expect(:id).upcase
    raise ActiveRecord::RecordNotFound unless ISO3166::Country[@country_code]

    @country = CountryPresenter.new(@country_code)
  end
end
