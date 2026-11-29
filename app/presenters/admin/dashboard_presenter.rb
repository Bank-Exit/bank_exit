module Admin
  class DashboardPresenter < StatisticsPresenter
    include MerchantsHelper

    private

    def today_merchants
      base_merchants.where(
        created_at: today.beginning_of_day..today
      ).count
    end
  end
end
