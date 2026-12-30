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

  test 'should count each Bitcoin merchant once, whatever their payment methods' do
    # Onchain, Lightning and contactless at once: counted once.
    FactoryBot.create(:merchant, :bitcoin, :lightning, :lightning_contactless)
    # Companion app, stored next to the `lightning` name: counted once.
    FactoryBot.create(:merchant, :lightning_companion_app)
    # Excluded from the visible merchants, so from the Bitcoin total too.
    FactoryBot.create(:merchant, :lightning, deleted_at: 1.day.ago)
    FactoryBot.create(:merchant, :lightning, category: 'atm')
    FactoryBot.create(:merchant, :monero)

    presenter = StatisticsPresenter.new

    assert_equal 3, presenter.merchants_statistics[:enabled]
    assert_equal 2, presenter.coins_statistics[:bitcoin_world]
  end
end
