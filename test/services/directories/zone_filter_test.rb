require 'test_helper'

module Directories
  class ZoneFilterTest < ActiveSupport::TestCase
    ZONES = {
      world: { mode: :world, value: '' },
      continent_asia: { mode: :continent, value: 'AS' },
      country_france: { mode: :country, value: 'FR' },
      region_ile_de_france: { mode: :region, value: 'FR-IDF' },
      department_paris: { mode: :department, value: 'FR-75' },
      city_paris: { mode: :city, value: 'Paris' },
      region_madrid: { mode: :region, value: 'ES-MD' },
      department_madrid: { mode: :department, value: 'ES-M' },
      city_madrid: { mode: :city, value: 'Madrid' },
      city_tokyo: { mode: :city, value: 'Tokyo' }
    }.freeze

    setup do
      FactoryBot.create(:directory) # Without delivery zone

      @directories = ZONES.transform_values { FactoryBot.create(:delivery_zone, **it).deliverable }
    end

    # Filter => zones of the matching directories
    {
      { world: '1' } => %i[world],
      { continent: 'AS' } => %i[world continent_asia],
      { continent: 'as' } => %i[world continent_asia],
      { country: 'FR' } => %i[world country_france],
      { country: 'fr' } => %i[world country_france],
      { continent: 'XX' } => [],
      { country: 'XX' } => [],
      { region: 'FR-IDF' } => %i[world country_france region_ile_de_france],
      { department: 'FR-75' } => %i[world country_france region_ile_de_france department_paris],
      { city: 'Paris' } => %i[world country_france region_ile_de_france department_paris city_paris],
      { city: 'Madrid' } => %i[world region_madrid department_madrid city_madrid],
      # A town, without department in its geocoding
      { city: 'Jossigny' } => %i[world country_france region_ile_de_france],
      # Without city name nor department in its geocoding
      { city: 'Tokyo' } => %i[world continent_asia city_tokyo],
      # Cannot be geocoded
      { city: 'Atlantis' } => []
    }.each do |filter, zones|
      test "should list the directories delivering to #{filter}" do
        assert_contains_exactly @directories.values_at(*zones), ZoneFilter.call(Directory.enabled, **filter)
      end
    end

    test 'should accept string keys' do
      filter = { 'country' => 'FR' }

      assert_contains_exactly @directories.values_at(:world, :country_france),
                              ZoneFilter.call(Directory.enabled, **filter)
    end
  end
end
