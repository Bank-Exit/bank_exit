module Admin
  class DirectoriesController < BaseController
    include Exportable

    # The columns of the CSV and the keys of the JSON export, in order.
    # The name and the description are read in the current locale, with the
    # English fallback. The associations are flattened in one cell each:
    # the enabled coins, contact ways and delivery zones, and the weblinks.
    EXPORT_ATTRIBUTES = %i[
      name description category spotlight enabled position merchant_id
      address coins contacts weblinks delivery_zones
      created_at updated_at
    ].freeze

    before_action :set_directory, only: %i[
      edit update destroy update_position
    ]

    helper_method :show_disabled?, :filters_in_use, :filter_params, :directories_list_url

    add_breadcrumb :i18n_resource_name, :admin_directories_path

    # @route GET /fr/admin/directory {locale: "fr"} (admin_directories_fr)
    # @route GET /es/admin/directory {locale: "es"} (admin_directories_es)
    # @route GET /de/admin/directory {locale: "de"} (admin_directories_de)
    # @route GET /it/admin/directory {locale: "it"} (admin_directories_it)
    # @route GET /en/admin/directory {locale: "en"} (admin_directories_en)
    # @route GET /admin/directory
    def index
      authorize!

      remember_url(:admin_directories_referer_url, request.url)

      directories = filter_directories(Directory.all)

      @tab_counts = {
        enabled: directories.enabled.count,
        disabled: directories.disabled.count
      }

      @directories = current_tab(directories)
    end

    # @route GET /fr/admin/directory/export {locale: "fr"} (export_admin_directories_fr)
    # @route GET /es/admin/directory/export {locale: "es"} (export_admin_directories_es)
    # @route GET /de/admin/directory/export {locale: "de"} (export_admin_directories_de)
    # @route GET /it/admin/directory/export {locale: "it"} (export_admin_directories_it)
    # @route GET /en/admin/directory/export {locale: "en"} (export_admin_directories_en)
    # @route GET /admin/directory/export
    def export
      authorize!

      directories = current_tab_scope(filter_directories(Directory.all))
                    .includes(:address, :enabled_coin_wallets, :enabled_contact_ways,
                              :enabled_delivery_zones, :weblinks)
      rows = directories.map { |directory| export_attributes(directory) }

      respond_to_export(
        rows,
        headers: EXPORT_ATTRIBUTES,
        filename: "directories-#{Date.current}"
      )
    end

    # @route GET /fr/admin/directory/new {locale: "fr"} (new_admin_directory_fr)
    # @route GET /es/admin/directory/new {locale: "es"} (new_admin_directory_es)
    # @route GET /de/admin/directory/new {locale: "de"} (new_admin_directory_de)
    # @route GET /it/admin/directory/new {locale: "it"} (new_admin_directory_it)
    # @route GET /en/admin/directory/new {locale: "en"} (new_admin_directory_en)
    # @route GET /admin/directory/new
    def new
      authorize!

      @directory = Directory.new
      @directory.build_address

      add_breadcrumb t('add'), :new_admin_directory_path
    end

    # @route GET /fr/admin/directory/:id/edit {locale: "fr"} (edit_admin_directory_fr)
    # @route GET /es/admin/directory/:id/edit {locale: "es"} (edit_admin_directory_es)
    # @route GET /de/admin/directory/:id/edit {locale: "de"} (edit_admin_directory_de)
    # @route GET /it/admin/directory/:id/edit {locale: "it"} (edit_admin_directory_it)
    # @route GET /en/admin/directory/:id/edit {locale: "en"} (edit_admin_directory_en)
    # @route GET /admin/directory/:id/edit
    def edit
      authorize! @directory

      @directory.build_address if @directory.address.blank?

      add_breadcrumb @directory.name, :edit_admin_directory_path
    end

    # @route POST /fr/admin/directory {locale: "fr"} (admin_directories_fr)
    # @route POST /es/admin/directory {locale: "es"} (admin_directories_es)
    # @route POST /de/admin/directory {locale: "de"} (admin_directories_de)
    # @route POST /it/admin/directory {locale: "it"} (admin_directories_it)
    # @route POST /en/admin/directory {locale: "en"} (admin_directories_en)
    # @route POST /admin/directory
    def create
      authorize!

      @directory = Directory.new(directory_params)

      if @directory.save
        flash[:notice] = t('.notice')

        redirect_to admin_directories_path
      else
        @directory.build_address if @directory.address.blank?

        render :new, status: :unprocessable_content
      end
    end

    # @route PATCH /fr/admin/directory/:id {locale: "fr"} (admin_directory_fr)
    # @route PATCH /es/admin/directory/:id {locale: "es"} (admin_directory_es)
    # @route PATCH /de/admin/directory/:id {locale: "de"} (admin_directory_de)
    # @route PATCH /it/admin/directory/:id {locale: "it"} (admin_directory_it)
    # @route PATCH /en/admin/directory/:id {locale: "en"} (admin_directory_en)
    # @route PATCH /admin/directory/:id
    # @route PUT /fr/admin/directory/:id {locale: "fr"} (admin_directory_fr)
    # @route PUT /es/admin/directory/:id {locale: "es"} (admin_directory_es)
    # @route PUT /de/admin/directory/:id {locale: "de"} (admin_directory_de)
    # @route PUT /it/admin/directory/:id {locale: "it"} (admin_directory_it)
    # @route PUT /en/admin/directory/:id {locale: "en"} (admin_directory_en)
    # @route PUT /admin/directory/:id
    def update
      authorize! @directory

      if @directory.update(directory_params)
        flash[:notice] = t('.notice')

        redirect_to directories_list_url
      else
        @directory.build_address if @directory.address.blank?

        render :edit, status: :unprocessable_content
      end
    end

    # @route DELETE /fr/admin/directory/:id {locale: "fr"} (admin_directory_fr)
    # @route DELETE /es/admin/directory/:id {locale: "es"} (admin_directory_es)
    # @route DELETE /de/admin/directory/:id {locale: "de"} (admin_directory_de)
    # @route DELETE /it/admin/directory/:id {locale: "it"} (admin_directory_it)
    # @route DELETE /en/admin/directory/:id {locale: "en"} (admin_directory_en)
    # @route DELETE /admin/directory/:id
    def destroy
      authorize! @directory

      @directory.destroy

      flash[:notice] = t('.notice')

      redirect_to directories_list_url
    end

    # @route PATCH /fr/admin/directory/:id/update_position {locale: "fr"} (update_position_admin_directory_fr)
    # @route PATCH /es/admin/directory/:id/update_position {locale: "es"} (update_position_admin_directory_es)
    # @route PATCH /de/admin/directory/:id/update_position {locale: "de"} (update_position_admin_directory_de)
    # @route PATCH /it/admin/directory/:id/update_position {locale: "it"} (update_position_admin_directory_it)
    # @route PATCH /en/admin/directory/:id/update_position {locale: "en"} (update_position_admin_directory_en)
    # @route PATCH /admin/directory/:id/update_position
    def update_position
      authorize! @directory

      if @directory.update(directory_params.slice(:position))
        @directories = current_tab(filter_directories(Directory.all))
      else
        head :unprocessable_content
      end
    end

    private

    # The list as it was left, with its filters.
    def directories_list_url
      session[:admin_directories_referer_url].presence || admin_directories_path
    end

    def directory_params
      params.expect(directory: [
                      :position, :enabled, :spotlight,
                      :logo, :banner, :category,
                      :remove_logo, :remove_banner,
                      *localized_attributes(:name, :description),
                      {
                        address_attributes: %i[id label],
                        coin_wallets_attributes: [%i[
                          id coin public_address enabled _destroy
                        ]],
                        delivery_zones_attributes: [%i[
                          id mode value enabled _destroy
                        ]],
                        contact_ways_attributes: [%i[
                          id role value enabled _destroy
                        ]],
                        weblinks_attributes: [%i[
                          id url title enabled _destroy
                        ]]
                      }
                    ])
    end

    def set_directory
      @directory = Directory.find(params.expect(:id))
    end

    def filter_directories(directories)
      directories = directories.mobility_search(filter_params[:query]) if filter_params[:query].present?
      directories = directories.by_category(filter_params[:category]) if filter_params[:category].present?
      directories = directories.spotlights if filter_params[:spotlight] == '1'
      # In a subquery: a directory has several wallets.
      directories = directories.where(id: Directory.by_coins(filter_params[:coins])) if filter_params[:coins].present?

      directories
    end

    # The directories of the current tab, ordered by position, without the
    # preloads and the decoration of the list.
    def current_tab_scope(directories)
      directories = show_disabled? ? directories.disabled : directories.enabled

      directories.by_position
    end

    def current_tab(directories)
      current_tab_scope(directories)
        .includes(:address, :coin_wallets, :contact_ways, :logo_attachment)
        .decorated
    end

    def export_attributes(directory)
      {
        name: directory.name,
        description: directory.description,
        category: directory.category,
        spotlight: directory.spotlight,
        enabled: directory.enabled,
        position: directory.position,
        merchant_id: directory.merchant_id,
        address: directory.address&.label,
        coins: directory.enabled_coin_wallets.map(&:coin).join(', '),
        contacts: directory.enabled_contact_ways.map do |contact_way|
          "#{contact_way.role}: #{contact_way.value}"
        end.join(', '),
        weblinks: directory.weblinks.map(&:url).join(', '),
        delivery_zones: directory.enabled_delivery_zones.map(&:value).join(', '),
        created_at: directory.created_at,
        updated_at: directory.updated_at
      }
    end

    # Tab and filters in use, without the blank ones (`coins[]=` included).
    def filter_params
      @filter_params ||= begin
        filters = params.permit(:query, :category, :show_disabled, :spotlight, coins: [])
        filters[:coins] = filters[:coins].compact_blank if filters[:coins]
        filters.compact_blank
      end
    end

    def show_disabled?
      filter_params[:show_disabled] == '1'
    end

    # Kept from a tab to the other.
    def filters_in_use
      filter_params.except(:show_disabled)
    end
  end
end
