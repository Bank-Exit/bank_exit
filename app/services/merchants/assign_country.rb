module Merchants
  class AssignCountry < ApplicationService
    # Islands, municipalities and territories that Geocoder attaches to
    # another country, by the country name it returns.
    COUNTRY_CODES_BY_NAME = {
      'Aruba' => 'AW',
      'Curacao' => 'CW',
      'Sint Maarten' => 'SX'
    }.freeze

    # Delay in seconds between two Geocoder lookups, to prevent
    # `429 Too Many Requests`. The tests, whose lookups are stubbed,
    # remove it.
    class_attribute :lookup_delay, default: 1

    attr_reader :payload_countries

    def initialize(initial_scope = nil)
      @initial_scope = initial_scope
      @payload_countries = []
    end

    def call
      merchants.find_in_batches(batch_size: 300) do |group|
        data = group.filter_map { country_attributes(it) }
        next if data.empty?

        Merchant.upsert_all(data, unique_by: :id)

        payload_countries.concat(data)
      end

      payload_countries
    end

    private

    # @return [Hash, nil] id, country and continent of the merchant, nil when
    #   its location or its country is unknown
    def country_attributes(merchant)
      return unless merchant.latitude && merchant.longitude

      result = Geocoder.search([merchant.latitude, merchant.longitude]).first

      # After each lookup, even without result: it counts in the rate limit.
      sleep lookup_delay

      country_code = result&.country_code&.upcase
      return unless country_code

      country_code = precise_country_code(result, country_code)

      {
        id: merchant.id,
        country: country_code,
        continent_code: COUNTRY_TO_CONTINENT[country_code]
      }
    end

    def merchants
      @merchants ||= @initial_scope || Merchant.where(country: nil)
    end

    # @return [String] the code of the territory when the geocoder returns
    #   its parent country
    def precise_country_code(result, country_code)
      # Use accurate French DOM/TOM country code
      # instead of the main country
      country_code = handle_country_state(result.state) || country_code

      country_code = COUNTRY_CODES_BY_NAME.fetch(result.country, country_code)
      # Bonaire, Sint Eustatius and Saba
      country_code = 'BQ' if result.data.dig('address', 'ISO3166-2-lvl8')&.starts_with?('BQ-')

      country_code
    end

    def handle_country_state(state)
      {
        'French Polynesia' => 'PF',
        'Guadeloupe' => 'GP',
        'Martinique' => 'MQ',
        'Reunion' => 'RE',
        'Mayotte' => 'YT',
        'Guam' => 'GU',
        'Puerto Rico' => 'PR'
      }[state]
    end
  end
end
