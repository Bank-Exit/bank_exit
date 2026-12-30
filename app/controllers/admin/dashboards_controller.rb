module Admin
  class DashboardsController < BaseController
    ACTIVITIES_LIMIT = 7

    # @route GET /fr/admin {locale: "fr"} (admin_root_fr)
    # @route GET /es/admin {locale: "es"} (admin_root_es)
    # @route GET /de/admin {locale: "de"} (admin_root_de)
    # @route GET /it/admin {locale: "it"} (admin_root_it)
    # @route GET /en/admin {locale: "en"} (admin_root_en)
    # @route GET /admin
    # @route GET /fr/admin/dashboard {locale: "fr"} (admin_dashboard_fr)
    # @route GET /es/admin/dashboard {locale: "es"} (admin_dashboard_es)
    # @route GET /de/admin/dashboard {locale: "de"} (admin_dashboard_de)
    # @route GET /it/admin/dashboard {locale: "it"} (admin_dashboard_it)
    # @route GET /en/admin/dashboard {locale: "en"} (admin_dashboard_en)
    # @route GET /admin/dashboard
    def show
      @dashboard_presenter = Admin::DashboardPresenter.new

      @merchants_statistics = @dashboard_presenter.merchants_statistics
      @countries_statistics = @dashboard_presenter.countries_statistics
      @categories_statistics = @dashboard_presenter.categories_statistics
      @coins_statistics = @dashboard_presenter.coins_statistics
      @directories_statistics = @dashboard_presenter.directories_statistics
      @years = @dashboard_presenter.merchants_years
      @year = @years.find { it.to_s == params[:year] }
      @merchants_by_day = @dashboard_presenter.merchants_by_day(year: @year)
      @trends = @dashboard_presenter.trends
      @activities = recent_activities
    end

    private

    # Last records of every kind the user can manage, the most recent first.
    def recent_activities
      records = Directory.reorder(created_at: :desc).limit(ACTIVITIES_LIMIT).to_a
      records += recent_syncs if allowed_to?(:index?, with: Admin::MerchantSyncPolicy)
      records += recent_comments if allowed_to?(:index?, Comment, with: Admin::CommentPolicy)

      records.max_by(ACTIVITIES_LIMIT, &:created_at)
    end

    # Without the payloads, which hold thousands of merchants.
    def recent_syncs
      MerchantSync.sync
                  .select(:id, :mode, :status, :added_merchants_count, :updated_merchants_count,
                          :soft_deleted_merchants_count, :created_at)
                  .order(created_at: :desc)
                  .limit(ACTIVITIES_LIMIT)
    end

    def recent_comments
      Comment.available.includes(:commentable).by_recency.limit(ACTIVITIES_LIMIT)
    end
  end
end
