module API
  class StatisticsPresenter < ::StatisticsPresenter
    private

    def country_entry(code, count)
      {
        iso: code,
        continent: COUNTRY_TO_CONTINENT[code.to_s.upcase],
        flag: ISO3166::Country[code].emoji_flag,
        name: CountryPresenter.new(code).name,
        count: count
      }
    end

    def merchants_categories_podium
      base_merchants
        .group(:category)
        .order(count_all: :desc)
        .limit(3)
        .count
        .map do |k, v|
          {
            original_name: k,
            human_name: I18n.t(k, scope: :categories),
            count: v
          }
        end
    end
  end
end
