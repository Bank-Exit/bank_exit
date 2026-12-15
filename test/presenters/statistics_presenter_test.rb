require 'test_helper'

class StatisticsPresenterTest < ActiveSupport::TestCase
  test 'should count the Monero merchants by country with the name of the country' do
    FactoryBot.create_list(:merchant, 2, :monero, country: 'FR')

    assert_equal [[CountryPresenter.new('FR').name, 2, 'FR']],
                 StatisticsPresenter.new.countries_statistics[:monero_by_country]
  end

  test 'should describe each country of the API statistics' do
    FactoryBot.create_list(:merchant, 2, :monero, country: 'FR')

    entry = API::StatisticsPresenter.new.countries_statistics[:monero_by_country].sole

    assert_equal({ iso: 'FR', name: CountryPresenter.new('FR').name, count: 2 }, entry.slice(:iso, :name, :count))
    assert_equal ISO3166::Country['FR'].emoji_flag, entry[:flag]
  end
end
