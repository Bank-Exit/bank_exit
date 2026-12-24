module API
  class StatisticsPresenter < ::StatisticsPresenter
    private

    # The country of a merchant is unknown until a sync assigns it.
    def merchants_by_country(merchants)
      super(merchants.where.not(country: [nil, '']))
    end

    def country_entry(code, count)
      country = CountryPresenter.new(code)

      {
        iso: code,
        continent: COUNTRY_TO_CONTINENT[code.to_s.upcase],
        flag: country.flag,
        name: country.name,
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
