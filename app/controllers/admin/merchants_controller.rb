module Admin
  class MerchantsController < BaseController
    include Exportable

    # The columns of the CSV and the keys of the JSON export, in order.
    # The name and the description are read in the current locale, with the
    # English fallback. The heavy JSON columns (coins, geometry, raw feature,
    # opening slots) are skipped.
    EXPORT_ATTRIBUTES = (
      %i[
        name description identifier original_identifier category
        house_number street postcode city country continent_code full_address
        latitude longitude website email phone opening_hours
        bitcoin lightning contact_less monero june silver gold
        delivery delivery_zone ask_kyc time_zone last_survey_on
        comments_count created_at updated_at deleted_at
      ] + Merchant::SOCIAL_NETWORKS.map { :"contact_#{it}" }
    ).freeze

    before_action :set_merchant, only: %i[
      show edit update destroy
    ]

    helper_method :merchants_list_url, :show_deleted?, :filters_in_use

    add_breadcrumb :i18n_resource_name, :admin_merchants_path

    # @route GET /fr/admin/merchants {locale: "fr"} (admin_merchants_fr)
    # @route GET /es/admin/merchants {locale: "es"} (admin_merchants_es)
    # @route GET /de/admin/merchants {locale: "de"} (admin_merchants_de)
    # @route GET /it/admin/merchants {locale: "it"} (admin_merchants_it)
    # @route GET /en/admin/merchants {locale: "en"} (admin_merchants_en)
    # @route GET /admin/merchants
    def index
      authorize!

      remember_url(:admin_merchant_referer_url, request.url)

      @dashboard_presenter = Admin::DashboardPresenter.new

      merchants = filtered_merchants

      @tab_counts = {
        enabled: merchants.available.count(:all),
        disabled: merchants.deleted.count(:all)
      }

      @merchant_sync = MerchantSync.sync.last

      @pagy, merchants = pagy(:offset, current_tab(merchants).with_attached_logo)
      @merchants = merchants.decorated
    end

    # @route GET /fr/admin/merchants/export {locale: "fr"} (export_admin_merchants_fr)
    # @route GET /es/admin/merchants/export {locale: "es"} (export_admin_merchants_es)
    # @route GET /de/admin/merchants/export {locale: "de"} (export_admin_merchants_de)
    # @route GET /it/admin/merchants/export {locale: "it"} (export_admin_merchants_it)
    # @route GET /en/admin/merchants/export {locale: "en"} (export_admin_merchants_en)
    # @route GET /admin/merchants/export
    def export
      authorize!

      merchants = current_tab(filtered_merchants)
      rows = merchants.map { |merchant| export_attributes(merchant) }

      respond_to_export(
        rows,
        headers: EXPORT_ATTRIBUTES,
        filename: "merchants-#{Date.current}"
      )
    end

    # @route GET /fr/admin/merchants/:id {locale: "fr"} (admin_merchant_fr)
    # @route GET /es/admin/merchants/:id {locale: "es"} (admin_merchant_es)
    # @route GET /de/admin/merchants/:id {locale: "de"} (admin_merchant_de)
    # @route GET /it/admin/merchants/:id {locale: "it"} (admin_merchant_it)
    # @route GET /en/admin/merchants/:id {locale: "en"} (admin_merchant_en)
    # @route GET /admin/merchants/:id
    def show
      authorize! @merchant

      @pagy, @comments = pagy(:offset, @merchant.comments.by_recency)

      add_breadcrumb @merchant.name, :admin_merchant_path

      set_meta_tags title: @merchant.name
    end

    # @route GET /fr/admin/merchants/:id/edit {locale: "fr"} (edit_admin_merchant_fr)
    # @route GET /es/admin/merchants/:id/edit {locale: "es"} (edit_admin_merchant_es)
    # @route GET /de/admin/merchants/:id/edit {locale: "de"} (edit_admin_merchant_de)
    # @route GET /it/admin/merchants/:id/edit {locale: "it"} (edit_admin_merchant_it)
    # @route GET /en/admin/merchants/:id/edit {locale: "en"} (edit_admin_merchant_en)
    # @route GET /admin/merchants/:id/edit
    def edit
      authorize! @merchant

      add_breadcrumb @merchant.name, :admin_merchant_path
      add_breadcrumb t('edit'), :edit_admin_merchant_path
    end

    # @route PATCH /fr/admin/merchants/:id {locale: "fr"} (admin_merchant_fr)
    # @route PATCH /es/admin/merchants/:id {locale: "es"} (admin_merchant_es)
    # @route PATCH /de/admin/merchants/:id {locale: "de"} (admin_merchant_de)
    # @route PATCH /it/admin/merchants/:id {locale: "it"} (admin_merchant_it)
    # @route PATCH /en/admin/merchants/:id {locale: "en"} (admin_merchant_en)
    # @route PATCH /admin/merchants/:id
    # @route PUT /fr/admin/merchants/:id {locale: "fr"} (admin_merchant_fr)
    # @route PUT /es/admin/merchants/:id {locale: "es"} (admin_merchant_es)
    # @route PUT /de/admin/merchants/:id {locale: "de"} (admin_merchant_de)
    # @route PUT /it/admin/merchants/:id {locale: "it"} (admin_merchant_it)
    # @route PUT /en/admin/merchants/:id {locale: "en"} (admin_merchant_en)
    # @route PUT /admin/merchants/:id
    def update
      authorize! @merchant

      if @merchant.update(merchant_update_params)
        Merchant.expire_cache!

        flash[:notice] = t('.notice')

        redirect_to merchants_list_url
      else
        render :edit, status: :unprocessable_content
      end
    end

    # @route DELETE /fr/admin/merchants/:id {locale: "fr"} (admin_merchant_fr)
    # @route DELETE /es/admin/merchants/:id {locale: "es"} (admin_merchant_es)
    # @route DELETE /de/admin/merchants/:id {locale: "de"} (admin_merchant_de)
    # @route DELETE /it/admin/merchants/:id {locale: "it"} (admin_merchant_it)
    # @route DELETE /en/admin/merchants/:id {locale: "en"} (admin_merchant_en)
    # @route DELETE /admin/merchants/:id
    def destroy
      authorize! @merchant

      @merchant.destroy
      Merchant.expire_cache!

      flash[:notice] = t('.notice')

      redirect_back_or_to admin_merchants_path(show_deleted: true)
    end

    private

    # The list as it was left, with its filters and its page.
    def merchants_list_url
      session[:admin_merchant_referer_url].presence || admin_merchants_path
    end

    # The merchants matching the search and the filters, before the tab.
    def filtered_merchants
      merchants = FilterMerchants.call(
        Merchant.all,
        query: query,
        category: category,
        country: country,
        coins: coins,
        with_atms: true
      )
      # Rely on the counter cache to avoid a `JOIN` (and its `DISTINCT`).
      merchants = merchants.where(comments_count: 1..) if with_comments?

      merchants
    end

    # The merchants of the current tab.
    def current_tab(merchants)
      if show_deleted?
        merchants.deleted.reorder(deleted_at: :desc)
      else
        merchants.available.reorder(updated_at: :desc)
      end
    end

    def export_attributes(merchant)
      EXPORT_ATTRIBUTES.index_with { |attribute| merchant.public_send(attribute) }
    end

    def merchant_params
      @merchant_params ||= params.permit(
        :query, :category, :country,
        :with_comments, :show_deleted, coins: []
      )
    end

    def merchant_update_params
      params.expect(
        merchant: %i[
          logo banner remove_logo remove_banner time_zone
        ]
      )
    end

    def set_merchant
      @merchant = Merchant.find_by_param!(params.expect(:id)).decorate
    end

    def query
      @query ||= merchant_params[:query]
    end

    def category
      @category ||= merchant_params[:category]
    end

    def country
      @country ||= merchant_params[:country]
    end

    def coins
      @coins ||= merchant_params[:coins] || []
    end

    def with_comments?
      merchant_params[:with_comments] == '1'
    end

    def show_deleted?
      merchant_params[:show_deleted] == 'true'
    end

    # Kept from a tab to the other.
    def filters_in_use
      merchant_params.except(:show_deleted).compact_blank
    end
  end
end
