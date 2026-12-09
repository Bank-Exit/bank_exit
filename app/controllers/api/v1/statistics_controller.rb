module API
  module V1
    class StatisticsController < BaseController
      # @route GET /fr/api/v1/statistics {format: :json, locale: "fr"} (api_v1_statistics_fr)
      # @route GET /es/api/v1/statistics {format: :json, locale: "es"} (api_v1_statistics_es)
      # @route GET /de/api/v1/statistics {format: :json, locale: "de"} (api_v1_statistics_de)
      # @route GET /it/api/v1/statistics {format: :json, locale: "it"} (api_v1_statistics_it)
      # @route GET /en/api/v1/statistics {format: :json, locale: "en"} (api_v1_statistics_en)
      # @route GET /api/v1/statistics {format: :json}
      def show
        render json: {
          data: statistics_data,
          links: {
            self: request.url
          }
        }
      end

      private

      # Cached like the statistics pages, and expired with them after each
      # synchronization of the merchants.
      def statistics_data
        Rails.cache.fetch(
          "api/v1/statistics:locale=#{I18n.locale}:with_atms=#{with_atms?}",
          expires_in: Statisticable::CACHE_EXPIRES_IN,
          version: Merchant.cache_version
        ) do
          presenter = API::StatisticsPresenter.new(include_atms: with_atms?)

          {
            merchants: merchants_data(presenter),
            directories: {
              total_count: presenter.directories_statistics[:enabled]
            }
          }
        end
      end

      def merchants_data(presenter)
        merchants = presenter.merchants_statistics
        countries = presenter.countries_statistics
        coins = presenter.coins_statistics

        {
          totals: { bitcoin: coins[:bitcoin_world], monero: coins[:monero_world], june: coins[:june_world] },
          new: { today: merchants[:today], yesterday: merchants[:yesterday] },
          last_update: merchant_sync&.ended_at&.iso8601,
          categories: { top: presenter.categories_statistics[:podium_categories] },
          by_countries: { monero: countries[:monero_by_country], june: countries[:june_by_country] }
        }
      end

      def with_atms?
        params[:atms] == 'true'
      end

      def merchant_sync
        @merchant_sync ||= MerchantSync.success.last
      end
    end
  end
end
