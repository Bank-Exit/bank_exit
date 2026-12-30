module Merchandable
  extend ActiveSupport::Concern

  private

  # Controllers give their filters by overriding `search_filters`.
  #
  # @return [MerchantSearchCriteria]
  def search_criteria
    @search_criteria ||= MerchantSearchCriteria.new(with_atms: with_atms?, **search_filters)
  end

  # @return [Hash] arguments of {MerchantSearchCriteria}, all optional
  def search_filters
    {}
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
      "#{I18n.locale}:#{search_criteria.cache_key}:ids",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: Merchant.cache_version
    ) do
      filtered_merchants.ids
    end
  end

  def merchants_markers
    @merchants_markers ||= Rails.cache.fetch(
      "#{I18n.locale}:#{search_criteria.cache_key}:json",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: Merchant.cache_version
    ) do
      # Markers order does not matter, skip the useless `ORDER BY`.
      merchants = filtered_merchants
                  .unscope(:order)
                  .select(:identifier, :original_identifier, :icon, :latitude, :longitude, :coins)

      merchants.decorated.map(&:to_osm_map)
    end
  end

  def with_atms?
    params[:include_atms] == '1' || session[:include_atms]
  end
end
