module Statisticable
  extend ActiveSupport::Concern

  private

  def set_statistics
    @statistics_presenter = StatisticsPresenter.new(include_atms: include_atms?)
    cache_version = Merchant.cache_version

    @merchants_statistics = Rails.cache.fetch(
      "concerns/statistics:merchants:#{cache_key_suffix}",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: cache_version
    ) do
      @statistics_presenter.merchants_statistics
    end

    @countries_statistics = Rails.cache.fetch(
      "concerns/statistics:countries:#{cache_key_suffix}",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: cache_version
    ) do
      @statistics_presenter.countries_statistics
    end

    @categories_statistics = Rails.cache.fetch(
      "concerns/statistics:categories:#{cache_key_suffix}",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: cache_version
    ) do
      @statistics_presenter.categories_statistics
    end

    @coins_statistics = Rails.cache.fetch(
      "concerns/statistics:grouped_coins:#{cache_key_suffix}",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: cache_version
    ) do
      @statistics_presenter.coins_statistics
    end

    @directories_statistics = Rails.cache.fetch(
      "concerns/statistics:directories:#{cache_key_suffix}",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: cache_version
    ) do
      @statistics_presenter.directories_statistics
    end
  end

  def cache_key_suffix
    "locale=#{I18n.locale}:with_atms=#{include_atms?}"
  end

  def include_atms?
    session[:include_atms]
  end
end
