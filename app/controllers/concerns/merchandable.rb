module Merchandable
  extend ActiveSupport::Concern

  CACHE_EXPIRES_IN = 6.hours

  private

  # Controllers customize the criteria by overriding the readers below.
  #
  # @return [MerchantSearchCriteria]
  def search_criteria
    @search_criteria ||= MerchantSearchCriteria.new(
      query: query,
      category: category,
      country: country,
      continent: continent,
      coins: coins,
      onchain_only: onchain_only?,
      delivery: delivery?,
      no_kyc: no_kyc?,
      with_atms: with_atms?,
      order_by_survey: order_by_survey?,
      open_now: open_now?,
      recently_added: recently_added?
    )
  end

  def filtered_merchants
    FilterMerchants.call(**search_criteria.to_h)
  end

  # Ordered ids of the merchants matching the current filters.
  #
  # Ids are plucked before being cached: caching the relation itself
  # would only store the query, which would then run on every request.
  #
  # @return [Array<Integer>]
  def merchant_ids
    @merchant_ids ||= Rails.cache.fetch(
      "#{search_criteria.cache_key}:ids",
      expires_in: CACHE_EXPIRES_IN,
      version: Merchant.cache_version
    ) do
      filtered_merchants.ids
    end
  end

  def merchants_markers
    @merchants_markers ||= Rails.cache.fetch(
      "#{I18n.locale}:#{search_criteria.cache_key}:json",
      expires_in: CACHE_EXPIRES_IN,
      version: Merchant.cache_version
    ) do
      # Markers order does not matter, skip the useless `ORDER BY`.
      merchants = filtered_merchants
                  .unscope(:order)
                  .select(:identifier, :icon, :latitude, :longitude, :coins)

      MerchantDecorator.wrap(merchants).map(&:to_osm_map)
    end
  end

  def query; end

  def category; end

  def country; end

  def continent; end

  def coins
    []
  end

  def onchain_only?
    false
  end

  def delivery?
    false
  end

  def no_kyc?
    false
  end

  def with_atms?
    params[:include_atms] == '1' || session[:include_atms]
  end

  def order_by_survey?
    false
  end

  def open_now?
    false
  end

  def recently_added?
    false
  end
end
