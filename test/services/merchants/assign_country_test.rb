require 'test_helper'

module Merchants
  class AssignCountryTest < ActiveSupport::TestCase
    # The Geocoder lookups are stubbed: they need no delay.
    setup do
      @lookup_delay = AssignCountry.lookup_delay
      AssignCountry.lookup_delay = 0
    end

    teardown do
      AssignCountry.lookup_delay = @lookup_delay
    end

    test 'should keep the country of a merchant' do
      merchant = FactoryBot.create(:merchant, latitude: 1.1, longitude: 2.2, country: 'CH', continent_code: 'EU')

      AssignCountry.call

      assert_equal %w[CH EU], [merchant.reload.country, merchant.continent_code]
    end

    # Location trait => country and continent
    {
      with_latlon: %w[FR EU],
      french_polynesia: %w[PF OC],
      guadeloupe: %w[GP NA],
      martinique: %w[MQ NA],
      reunion: %w[RE AF],
      mayotte: %w[YT AF],
      bonaire_na: %w[BQ NA], # ISO3166-2-lvl8 BQ-BO
      greater_london_eu: %w[GB EU], # ISO3166-2-lvl8 GB-SWK
      aruba: %w[AW NA],
      curacao: %w[CW NA],
      sint_maarten: %w[SX NA]
    }.each do |location, (country, continent)|
      test "should assign the country and continent of a merchant located by #{location}" do
        merchant = create_merchant_without_country(location)

        AssignCountry.call

        assert_equal [country, continent], [merchant.reload.country, merchant.continent_code]
      end
    end

    test 'should assign no country to a merchant out of any country' do
      merchant = create_merchant_without_country(:atlantic_ocean)

      AssignCountry.call

      assert_nil merchant.reload.country
    end

    test 'should expire the merchants cache after a standalone assignment' do
      create_merchant_without_country(:with_latlon)

      cache_expiration_count = count_calls(Merchant, :expire_cache!) { AssignCountry.call }

      assert_equal 1, cache_expiration_count
    end

    test 'should wait after a lookup giving no country' do
      create_merchant_without_country(:atlantic_ocean)
      AssignCountry.lookup_delay = 1
      service = AssignCountry.new
      delays = []

      stub_method(service, :sleep, ->(_original, delay) { delays << delay }) do
        service.call
      end

      assert_equal [1], delays
    end

    private

    # Skips the validations, which require a country.
    def create_merchant_without_country(location)
      FactoryBot.build(:merchant, location, country: nil).tap { it.save(validate: false) }
    end
  end
end
