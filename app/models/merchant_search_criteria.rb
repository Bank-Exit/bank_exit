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
  :onchain_only, :delivery, :no_kyc, :with_atms, :order_by_survey
) do
  def initialize(query: nil, category: nil, country: nil, continent: nil, coins: [],
                 onchain_only: false, delivery: false, no_kyc: false, with_atms: false, order_by_survey: false)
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
      order_by_survey: truthy?(order_by_survey)
    )
  end

  # Starts with `MERCHANTS_FILTER`. Cache it with {Merchant.cache_version},
  # so that it expires after each synchronization.
  #
  # @return [String]
  def cache_key
    [
      'MERCHANTS_FILTER',
      ("query=#{query}" if query),
      ("category=#{category}" if category),
      ("country=#{country}" if country),
      ("continent=#{continent}" if continent),
      ("coins=#{coins.join('-')}" if coins.any?),
      "onchain_only=#{onchain_only}",
      "delivery=#{delivery}",
      "no-kyc=#{no_kyc}",
      "atms=#{with_atms}",
      "order-survey=#{order_by_survey}"
    ].compact.join(':')
  end

  private

  def truthy?(value)
    ActiveModel::Type::Boolean.new.cast(value) == true
  end
end
