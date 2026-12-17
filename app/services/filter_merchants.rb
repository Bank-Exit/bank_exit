class FilterMerchants < ApplicationService
  # Coins whose name matches a `Merchant` scope. Bitcoin is handled
  # separately as it depends on the `onchain_only` option.
  COIN_SCOPES = %w[lightning monero june silver gold].freeze
  private_constant :COIN_SCOPES

  attr_reader :initial_scope, :query, :category,
              :country, :continent, :coins,
              :delivery, :no_kyc, :with_atms,
              :order_by_survey, :onchain_only, :open_now,
              :recently_added

  def initialize(initial_scope = Merchant.available,
                 query: '', category: 'all', country: 'all', continent: 'all', coins: [],
                 onchain_only: false, delivery: false, no_kyc: false, with_atms: false, order_by_survey: false,
                 open_now: false, recently_added: false)
    @initial_scope = initial_scope
    @query = query
    @category = category
    @country = country
    @continent = continent
    @coins = coins
    @onchain_only = onchain_only
    @delivery = delivery
    @no_kyc = no_kyc
    @with_atms = with_atms
    @order_by_survey = order_by_survey
    @open_now = open_now
    @recently_added = recently_added
  end

  def call
    merchants = ordered(initial_scope)
    merchants = merchants.where(delivery: true) if delivery
    merchants = merchants.by_query(query) if query.present?
    merchants = merchants.by_category(category) if filter?(category)
    merchants = by_location(merchants)
    merchants = merchants.no_kyc if no_kyc
    merchants = merchants.not_atms unless with_atms
    merchants = merchants.merge(Merchant.onchain_only) if onchain_only
    merchants = merchants.open_at(Time.current) if open_now
    merchants = merchants.recently_added if recently_added
    by_coins(merchants)
  end

  private

  # A blank value or `all` (kept for old URLs) does not filter.
  def filter?(value)
    value.present? && value != 'all'
  end

  def ordered(merchants)
    if order_by_survey
      merchants.order(Arel.sql('last_survey_on IS NULL, last_survey_on DESC'))
    else
      merchants.order(created_at: :desc)
    end
  end

  # The continent wins over the country when both are given.
  def by_location(merchants)
    if filter?(continent)
      merchants.by_continent(continent)
    elsif filter?(country)
      merchants.by_country(country)
    else
      merchants
    end
  end

  # Merchants accepting at least one of the selected coins.
  def by_coins(merchants)
    scopes = coin_scopes
    return merchants if scopes.empty?

    merchants.and(scopes.reduce(:or))
  end

  def coin_scopes
    scopes = (COIN_SCOPES & coins).map { Merchant.public_send(it) }
    return scopes unless coins.include?('bitcoin')

    [onchain_only ? Merchant.bitcoin_onchain : Merchant.bitcoin, *scopes]
  end
end
