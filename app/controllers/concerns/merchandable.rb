module Merchandable
  extend ActiveSupport::Concern

  CACHE_EXPIRES_IN = 6.hours

  private

  def filtered_merchants
    FilterMerchants.call(
      query: query,
      category: category,
      country: country,
      continent: continent,
      coins: coins,
      onchain_only: onchain_only?,
      delivery: delivery?,
      no_kyc: no_kyc?,
      with_atms: with_atms?,
      order_by_survey: order_by_survey?
    )
  end

  # Ordered ids of the merchants matching the current filters.
  #
  # Ids are plucked before being cached: caching the relation itself
  # would only store the query, which would then run on every request.
  #
  # @return [Array<Integer>]
  def merchant_ids
    @merchant_ids ||= Rails.cache.fetch(
      "#{merchants_cache_key}:ids",
      expires_in: CACHE_EXPIRES_IN
    ) do
      filtered_merchants.ids
    end
  end

  def merchants_markers
    @merchants_markers ||= Rails.cache.fetch(
      "#{I18n.locale}:#{merchants_cache_key}:json",
      expires_in: CACHE_EXPIRES_IN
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

  def merchants_cache_key
    @merchants_cache_key ||= [
      'MERCHANTS_FILTER',
      ("query=#{query}" if query.present?),
      ("category=#{category}" if category.present?),
      ("country=#{country}" if country.present?),
      ("continent=#{continent}" if continent.present?),
      ("coins=#{coins.join('-')}" if coins.any?),
      "onchain_only=#{onchain_only? || false}",
      "delivery=#{delivery? || false}",
      "no-kyc=#{no_kyc? || 'undefined'}",
      "atms=#{with_atms? || false}",
      "order-survey=#{order_by_survey? || false}"
    ].compact.join(':')
  end
end
