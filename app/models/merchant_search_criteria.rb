# Value object holding the search criteria given to {FilterMerchants}.
#
# Flags are cast to strict booleans so that a given set of criteria
# always produces the same {#cache_key}, whatever the input format
# (`true`, `"true"`, `"1"`, `nil`…).
#
# @example
#   criteria = MerchantSearchCriteria.new(coins: %w[monero], with_atms: '1')
#   FilterMerchants.call(**criteria.to_h)
#   criteria.cache_key #=> "MERCHANTS_FILTER:coins=monero:...:atms=true:..."
MerchantSearchCriteria = Data.define(
  :query, :category, :country, :continent, :coins,
  :onchain_only, :delivery, :no_kyc, :with_atms, :order_by_survey, :open_now,
  :recently_added
) do
  def initialize(query: nil, category: nil, country: nil, continent: nil, coins: [],
                 onchain_only: false, delivery: false, no_kyc: false, with_atms: false, order_by_survey: false,
                 open_now: false, recently_added: false)
    super(
      query: query.presence,
      category: category.presence,
      country: country.presence,
      continent: continent.presence,
      coins: Array(coins).compact_blank,
      onchain_only: truthy?(onchain_only),
      delivery: truthy?(delivery),
      no_kyc: truthy?(no_kyc),
      with_atms: truthy?(with_atms),
      order_by_survey: truthy?(order_by_survey),
      open_now: truthy?(open_now),
      recently_added: truthy?(recently_added)
    )
  end

  # Starts with `MERCHANTS_FILTER`. Cache it with {Merchant.cache_version},
  # so that it expires after each synchronization.
  #
  # With {#open_now}, it also changes every 5 minutes, so that the merchants
  # which open or close are listed at most 5 minutes late.
  #
  # The values given by the visitor are escaped: `FR:coins=monero` as a country
  # would otherwise share the key of the Monero merchants in France.
  #
  # @return [String]
  def cache_key
    [
      'MERCHANTS_FILTER',
      ("query=#{escape(query)}" if query),
      ("category=#{escape(category)}" if category),
      ("country=#{escape(country)}" if country),
      ("continent=#{escape(continent)}" if continent),
      ("coins=#{coins.map { escape(it) }.uniq.sort.join(',')}" if coins.any?),
      "onchain_only=#{onchain_only}",
      "delivery=#{delivery}",
      "no-kyc=#{no_kyc}",
      "atms=#{with_atms}",
      "order-survey=#{order_by_survey}",
      ("open-now=#{open_now_period}" if open_now),
      ("recently-added=#{recently_added}" if recently_added)
    ].compact.join(':')
  end

  private

  def escape(value)
    CGI.escape(value.to_s)
  end

  # The periods start on the hour, when most of the merchants open and close.
  #
  # @return [Integer] number of the current 5 minutes period since the epoch
  def open_now_period
    Time.current.to_i / 5.minutes.to_i
  end

  def truthy?(value)
    ActiveModel::Type::Boolean.new.cast(value) == true
  end
end
