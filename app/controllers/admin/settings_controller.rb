module Admin
  class SettingsController < BaseController
    before_action :set_setting

    # @route GET /fr/admin/setting/edit {locale: "fr"} (edit_admin_setting_fr)
    # @route GET /es/admin/setting/edit {locale: "es"} (edit_admin_setting_es)
    # @route GET /de/admin/setting/edit {locale: "de"} (edit_admin_setting_de)
    # @route GET /it/admin/setting/edit {locale: "it"} (edit_admin_setting_it)
    # @route GET /en/admin/setting/edit {locale: "en"} (edit_admin_setting_en)
    # @route GET /admin/setting/edit
    def edit
      authorize! @setting

      add_breadcrumb t('.title'), nil
    end

    # @route PATCH /fr/admin/setting {locale: "fr"} (admin_setting_fr)
    # @route PATCH /es/admin/setting {locale: "es"} (admin_setting_es)
    # @route PATCH /de/admin/setting {locale: "de"} (admin_setting_de)
    # @route PATCH /it/admin/setting {locale: "it"} (admin_setting_it)
    # @route PATCH /en/admin/setting {locale: "en"} (admin_setting_en)
    # @route PATCH /admin/setting
    # @route PUT /fr/admin/setting {locale: "fr"} (admin_setting_fr)
    # @route PUT /es/admin/setting {locale: "es"} (admin_setting_es)
    # @route PUT /de/admin/setting {locale: "de"} (admin_setting_de)
    # @route PUT /it/admin/setting {locale: "it"} (admin_setting_it)
    # @route PUT /en/admin/setting {locale: "en"} (admin_setting_en)
    # @route PUT /admin/setting
    def update
      authorize! @setting

      if @setting.update(setting_params)
        redirect_to edit_admin_setting_path, notice: t('.notice')
      else
        render :edit, status: :unprocessable_content
      end
    end

    private

    def set_setting
      @setting = Setting.current
    end

    def setting_params
      params.expect(setting: [
                      :merchants_sync_enabled, :merchants_sync_delay,
                      :map_zoom, :map_latitude, :map_longitude,
                      :map_view, :map_gesture_handling,
                      :embed_theme, :embed_country, :embed_continent,
                      :embed_gesture_handling, :embed_fit_bounds, :embed_clusters, :embed_attribution,
                      *Setting::FEATURES.map { :"#{it}_enabled" },
                      :nostr_relays, :nostr_base_url,
                      { embed_coins: [] }
                    ])
    end
  end
end
