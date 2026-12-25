module Admin
  class DashboardPresenter < StatisticsPresenter
    TREND_DAYS = 30
    BALANCE_MONTHS = 12
    TOP_CATEGORIES_SIZE = 20
    # `yes` is the value of OpenStreetMap for a category which is not specified.
    UNKNOWN_CATEGORIES = [nil, '', 'yes'].freeze

    # Next run of a recurring task of `config/recurring.yml`.
    #
    # @param key [String] key of the task
    # @return [Time, nil] nil when the jobs are not run by Solid Queue
    #   (e.g. in tests, without its tables) or the task is not scheduled
    def next_recurring_run_at(key)
      return unless ActiveJob::Base.queue_adapter_name == 'solid_queue'

      SolidQueue::RecurringTask.find_by(key: key)&.next_time
    end

    # Only the ones of the dashboard: the others are for the public page.
    def merchants_statistics
      { today: today_merchants }
    end

    # Only the most represented ones, whatever their kind.
    def categories_statistics
      { top: top_categories }
    end

    # Records added on each of the last days, by key figure.
    #
    # @return [Hash{Symbol => Hash{Date => Integer}}]
    def trends
      {
        merchants: base_merchants,
        monero_france: base_merchants.monero.in_france,
        monero_world: base_merchants.monero,
        june_world: base_merchants.june,
        directories: Directory.enabled
      }.transform_values { added_by_day(it) }
    end

    # Merchants added and disabled by the synchronizations of each month.
    #
    # @return [Array<Array(Date, Integer, Integer)>]
    def merchants_by_month
      syncs = MerchantSync.sync.group_by_month(:created_at, last: BALANCE_MONTHS)
      added = syncs.sum(:added_merchants_count)
      disabled = syncs.sum(:soft_deleted_merchants_count)

      added.map { |month, count| [month, count, disabled.fetch(month, 0)] }
    end

    # Count of merchants missing each detail, among all the ones listed in the
    # admin, ATMs included.
    #
    # @return [Hash{String => Integer}]
    def merchants_missing_details
      Merchant::DETAILS.keys.index_with { Merchant.available.missing_detail(it).count }
    end

    def available_merchants_count
      Merchant.available.count
    end

    # Years since the first merchant was added, the current one first.
    #
    # @return [Array<Integer>]
    def merchants_years
      first_year = base_merchants.minimum(:created_at)&.utc&.year || today.year

      (first_year..today.year).to_a.reverse
    end

    # Merchants added by day and country,
    # e.g. `{ date => { 'FR' => 3, 'CH' => 1 }, other_date => {} }`.
    #
    # @param year [Integer, nil] from January 1st to December 31st, or from the
    #   same day of the last year to today without it
    # @return [Hash{Date => Hash{String => Integer}}] the highest counts first
    def merchants_by_day(year: nil)
      days = year ? Date.new(year).all_year : (1.year.ago.to_date..today.to_date)
      # The days are grouped in UTC, see `config/initializers/groupdate.rb`.
      range = days.first.in_time_zone('UTC')..days.last.in_time_zone('UTC').end_of_day

      counts = base_merchants
               .group(:country)
               .group_by_day(:created_at, range: range, series: false)
               .count
      countries_by_day = days.index_with { {} }

      counts.sort_by { |_, count| -count }.each do |(country, day), count|
        countries_by_day[day][country] = count
      end

      countries_by_day
    end

    private

    def added_by_day(records)
      records.group_by_day(:created_at, last: TREND_DAYS).count
    end

    def top_categories
      counts = base_merchants
               .where.not(category: UNKNOWN_CATEGORIES)
               .group(:category)
               .order(count_all: :desc)
               .limit(TOP_CATEGORIES_SIZE)
               .count

      counts.map { |category, count| [I18n.t(category, scope: :categories), count, category] }
    end

    def today_merchants
      base_merchants.where(
        created_at: today.beginning_of_day..today
      ).count
    end
  end
end
