module API
  module V1
    class DirectoriesController < BaseController
      before_action :set_directory, only: :show

      # @route GET /fr/api/v1/directory {format: :json, locale: "fr"} (api_v1_directories_fr)
      # @route GET /es/api/v1/directory {format: :json, locale: "es"} (api_v1_directories_es)
      # @route GET /de/api/v1/directory {format: :json, locale: "de"} (api_v1_directories_de)
      # @route GET /it/api/v1/directory {format: :json, locale: "it"} (api_v1_directories_it)
      # @route GET /en/api/v1/directory {format: :json, locale: "en"} (api_v1_directories_en)
      # @route GET /api/v1/directory {format: :json}
      def index
        directories_filter = Directories::Filter.call(**directory_params)
        # `preload` rather than `includes`: the filter already uses `eager_load`,
        # which would turn every `includes` into an extra `JOIN`.
        directories = directories_filter.by_position.preload(
          :enabled_coin_wallets, :enabled_contact_ways, :enabled_delivery_zones,
          banner_attachment: :blob
        )
        directories = directories.preload(:available_comments) if with_comments?

        pagy, directories = pagy(directories, limit: per_page)

        args = with_comments? ? { view: :with_comments } : {}

        render_collection(directories, pagy: pagy, type: :directory, **args)
      end

      # @route GET /fr/api/v1/directory/:id {format: :json, locale: "fr"} (api_v1_directory_fr)
      # @route GET /es/api/v1/directory/:id {format: :json, locale: "es"} (api_v1_directory_es)
      # @route GET /de/api/v1/directory/:id {format: :json, locale: "de"} (api_v1_directory_de)
      # @route GET /it/api/v1/directory/:id {format: :json, locale: "it"} (api_v1_directory_it)
      # @route GET /en/api/v1/directory/:id {format: :json, locale: "en"} (api_v1_directory_en)
      # @route GET /api/v1/directory/:id {format: :json}
      def show
        args = with_comments? ? { view: :with_comments } : {}

        render_resource(@directory, type: :directory, **args)
      end

      private

      def directory_params
        @directory_params ||= params.permit(
          :per,
          :query, :category, :city, :postcode,
          :department, :region, :country,
          :continent, :world,
          coins: []
        )
      end

      def set_directory
        @directory = Directory.enabled.find(params.expect(:id))
      end

      def per
        directory_params[:per].to_i
      end
    end
  end
end
