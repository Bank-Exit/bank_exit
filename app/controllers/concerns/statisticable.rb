module Statisticable
  extend ActiveSupport::Concern

  private

  def set_statistics
    @statistics_presenter = StatisticsPresenter.new(include_atms: include_atms?)

    @merchants_statistics = cached_statistics(:merchants) { @statistics_presenter.merchants_statistics }
    @countries_statistics = cached_statistics(:countries) { @statistics_presenter.countries_statistics }
    @categories_statistics = cached_statistics(:categories) { @statistics_presenter.categories_statistics }
    @coins_statistics = cached_statistics(:grouped_coins) { @statistics_presenter.coins_statistics }
    @directories_statistics = cached_statistics(:directories) { @statistics_presenter.directories_statistics }
  end

  def cached_statistics(name, &)
    # Read once for all the statistics, as the version is itself cached.
    @merchants_cache_version ||= Merchant.cache_version

    Rails.cache.fetch(
      "concerns/statistics:#{name}:locale=#{I18n.locale}:with_atms=#{include_atms?}",
      expires_in: Merchant::CACHE_EXPIRES_IN,
      version: @merchants_cache_version,
      &
    )
  end

  def include_atms?
    params[:include_atms] == '1' || session[:include_atms]
  end
end
