class StatisticsPresenter < ApplicationPresenter
  WEST_EUROPEAN_COUNTRIES = %w[FR GB ES PT DE IT CH BE NL CZ].freeze
  NORTH_AMERICA_COUNTRIES = %w[CA US MX CU SV AU NZ].freeze
  SOUTH_AMERICA_COUNTRIES = %w[BR AR BO PY UY CL].freeze
  AFRICA_COUNTRIES = %w[ZA KE ZM RE].freeze
  BITCOIN_COINS = %w[bitcoin lightning lightning_companion_app lightning_contactless].freeze
  MAIN_COUNTRIES_LIMIT = 12
  MAIN_CATEGORIES = %w[bar cafe restaurant grocery farm].freeze
  PODIUM_SIZE = 3

  attr_reader :today, :yesterday, :include_atms

  def initialize(include_atms: false)
    @today = Time.current
    @yesterday = 1.day.ago
    @include_atms = include_atms
  end

  def merchants_statistics
    {
      enabled: merchants_enabled,
      today: today_merchants,
      yesterday: yesterday_merchants,
      two_weeks_range: merchants_two_weeks_range,
      merchants_west_europe_and_days: merchants_west_europe_and_days,
      merchants_north_america_and_days: merchants_north_america_and_days,
      merchants_south_america_and_days: merchants_south_america_and_days,
      merchants_africa_and_days: merchants_africa_and_days
    }
  end

  def countries_statistics
    {
      by_countries: merchants_by_countries,
      monero_in_france: merchants_monero_in_france,
      monero_by_country: merchants_monero_by_country,
      june_by_country: merchants_june_by_country
    }
  end

  def categories_statistics
    {
      by_main_categories: merchants_main_categories,
      podium_categories: merchants_categories_podium
    }
  end

  def coins_statistics
    {
      bitcoin_world: merchants_bitcoin_world,
      monero_world: merchants_monero_world,
      june_world: merchants_june_world,
      by_coins: merchants_coins,
      world_coins: merchants_world_coins,
      bitcoin_coins: merchants_bitcoin_coins,
      france_coins: merchants_france_coins
    }
  end

  def map_statistics
    {
      coins: {
        monero: merchants_monero_world,
        bitcoin: merchants_bitcoin_world,
        june: merchants_june_world
      },
      monero_countries: merchants_monero_main_countries
    }
  end

  def directories_statistics
    {
      enabled: directories_enabled,
      by_day: directories_by_day
    }
  end

  private

  def merchants_enabled
    base_merchants.count
  end

  # Statistics are cached: they must hold values, not lazy relations
  # that would run their query again on each rendering.

  def today_merchants
    base_merchants
      .where(created_at: today.all_day)
      .count
  end

  def yesterday_merchants
    base_merchants
      .where(created_at: yesterday.all_day)
      .count
  end

  def merchants_two_weeks_range
    base_merchants
      .group_by_day(
        :created_at, range: 2.weeks.ago..Time.current
      )
      .count
      .map { |k, v| [I18n.l(k, format: :short), v] }
  end

  def merchants_monero_in_france
    base_merchants.monero.in_france.count
  end

  def merchants_monero_by_country
    merchants_by_country(base_merchants.monero)
  end

  # Countries with the most Monero merchants first.
  def merchants_monero_main_countries
    merchants_monero_by_country
      .select { |_, _, code| code.present? }
      .max_by(MAIN_COUNTRIES_LIMIT) { |_, count, _| count }
  end

  def merchants_june_by_country
    merchants_by_country(base_merchants.june)
  end

  def merchants_by_countries
    merchants_by_country(base_merchants.where(country: WEST_EUROPEAN_COUNTRIES))
  end

  # @param merchants [ActiveRecord::Relation<Merchant>]
  # @return [Array] one entry by country, built by {#country_entry}
  def merchants_by_country(merchants)
    counts = merchants.group(:country).count

    counts.map { |code, count| country_entry(code, count) }
  end

  # @return [Array<(String, Integer, String)>] name, count and code of the country
  def country_entry(code, count)
    [CountryPresenter.new(code).name, count, code]
  end

  def merchants_west_europe_and_days
    merchants_by_area_and_days(WEST_EUROPEAN_COUNTRIES)
  end

  def merchants_north_america_and_days
    merchants_by_area_and_days(NORTH_AMERICA_COUNTRIES)
  end

  def merchants_south_america_and_days
    merchants_by_area_and_days(SOUTH_AMERICA_COUNTRIES)
  end

  def merchants_africa_and_days
    merchants_by_area_and_days(AFRICA_COUNTRIES)
  end

  def merchants_by_area_and_days(
    area,
    range_start: 2.weeks.ago.beginning_of_day,
    range_end: Time.current.end_of_day
  )
    range = range_start..range_end

    # A single grouped query for the whole area, e.g. `{ ['FR', date] => 3 }`
    counts = base_merchants
             .where(country: area)
             .group(:country)
             .group_by_day(:created_at, range: range, series: false)
             .count

    # Zeros are filled in for every country and day, even without any merchant.
    days = range_start.to_date..range_end.to_date

    area.each_with_object({}) do |country, hash|
      name = CountryPresenter.new(country).name

      days.each do |day|
        hash[[name, I18n.l(day, format: :short), country]] = counts.fetch([country, day], 0)
      end
    end
  end

  def merchants_main_categories
    base_merchants
      .where(category: MAIN_CATEGORIES)
      .group(:category).count
      .map do |k, v|
        [I18n.t(k, scope: :categories), v, k]
      end
  end

  def merchants_categories_podium
    base_merchants
      .group(:category)
      .order(count_all: :desc)
      .limit(PODIUM_SIZE)
      .count
      .map do |k, v|
        [k, I18n.t(k, scope: :categories), v]
      end
  end

  def merchants_bitcoin_world
    @merchants_bitcoin_world ||= base_merchants.bitcoin.count
  end

  def merchants_monero_world
    base_merchants.monero.count
  end

  def merchants_june_world
    base_merchants.june.count
  end

  def merchants_coins
    @merchants_coins ||= base_merchants.pluck(:coins).flatten.tally.map do |k, v|
      [Merchant.human_attribute_name(k), v, k]
    end
  end

  # Bitcoin is merged by merchant, not summed: many of them accept it both
  # onchain and with Lightning.
  def merchants_world_coins
    other_coins = merchants_coins.reject { |_, _, coin| BITCOIN_COINS.include?(coin) }

    [bitcoin_and_lightning_entry(merchants_bitcoin_world), *other_coins]
  end

  def merchants_bitcoin_coins
    counts = merchants_coins.to_h { |_, count, coin| [coin, count] }

    # A companion app merchant is stored with both the `lightning` and
    # `lightning_companion_app` names: the classic Lightning row excludes
    # them, as {Merchant#displayed_coin_names} does on the merchant pages.
    counts['lightning'] = counts.fetch('lightning', 0) - counts.fetch('lightning_companion_app', 0)

    BITCOIN_COINS.map do |coin|
      name = coin == 'bitcoin' ? 'Bitcoin onchain' : Merchant.human_attribute_name(coin)

      [name, counts.fetch(coin, 0), coin]
    end
  end

  def merchants_france_coins
    merchants = base_merchants.in_france

    other_coins = merchants.pluck(:coins).flatten.tally.except(*BITCOIN_COINS).map do |k, v|
      [Merchant.human_attribute_name(k), v, k]
    end

    [bitcoin_and_lightning_entry(merchants.bitcoin.count), *other_coins]
  end

  # @param count [Integer] merchants accepting Bitcoin onchain or with Lightning
  # @return [Array] entry of the coins charts, as one coin
  def bitcoin_and_lightning_entry(count)
    ['Bitcoin & LN', count, 'bitcoin']
  end

  def directories_enabled
    Directory.enabled.count
  end

  def directories_by_day
    Directory.enabled
             .group_by_day(
               :created_at,
               range: 1.month.ago..Date.current
             )
             .count.map do |k, v|
      [I18n.l(k, format: :short), v]
    end
  end

  def base_merchants
    @base_merchants ||= if include_atms
                          Merchant.available
                        else
                          Merchant.available.not_atms
                        end
  end
end
