class FilterMerchants < ApplicationService
  # Coins whose name matches a `Merchant` scope. Bitcoin is handled
  # separately as it depends on the `onchain_only` option.
  COIN_SCOPES = %w[monero june silver gold].freeze
  private_constant :COIN_SCOPES

  attr_reader :initial_scope, :query, :category,
              :country, :continent, :coins,
              :delivery, :no_kyc, :with_atms,
              :order_by_survey, :onchain_only

  def initialize(initial_scope = Merchant.available, query: '', category: 'all', country: 'all', continent: 'all', coins: [], onchain_only: false, delivery: false, no_kyc: false, with_atms: false, order_by_survey: false)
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
  end

  def call
    @merchants = initial_scope

    @merchants = if order_by_survey
                   @merchants.order(
                     Arel.sql('last_survey_on IS NULL, last_survey_on DESC')
                   )
                 else
                   @merchants.order(created_at: :desc)
                 end

    @merchants = @merchants.where(delivery: delivery) if delivery
    @merchants = @merchants.by_query(query) if query.present?
    @merchants = @merchants.by_category(category) if category.present? && category != 'all'

    # Ignore country if both params are present
    if continent.present? && continent != 'all'
      @merchants = @merchants.by_continent(continent)
    elsif country.present? && country != 'all'
      @merchants = @merchants.by_country(country)
    end

    @merchants = @merchants.no_kyc if no_kyc
    @merchants = @merchants.not_atms unless with_atms
    @merchants = @merchants.merge(Merchant.onchain_only) if onchain_only

    scopes = coin_scopes
    return @merchants if scopes.empty?

    # Merchants accepting at least one of the selected coins.
    @merchants.and(scopes.reduce(:or))
  end

  private

  def coin_scopes
    scopes = (COIN_SCOPES & coins).map { Merchant.public_send(it) }
    return scopes unless coins.include?('bitcoin')

    [onchain_only ? Merchant.bitcoin_onchain : Merchant.bitcoin, *scopes]
  end
end
