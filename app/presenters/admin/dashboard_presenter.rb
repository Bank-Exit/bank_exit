module Admin
  class DashboardPresenter < StatisticsPresenter
    # Next run of a recurring task of `config/recurring.yml`.
    #
    # @param key [String] key of the task
    # @return [Time, nil] nil when the jobs are not run by Solid Queue
    #   (e.g. in tests, without its tables) or the task is not scheduled
    def next_recurring_run_at(key)
      return unless ActiveJob::Base.queue_adapter_name == 'solid_queue'

      SolidQueue::RecurringTask.find_by(key: key)&.next_time
    end

    private

    def today_merchants
      base_merchants.where(
        created_at: today.beginning_of_day..today
      ).count
    end
  end
end
