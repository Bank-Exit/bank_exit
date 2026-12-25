require 'test_helper'

class GeocodeJobTest < ActiveJob::TestCase
  setup do
    @directory = FactoryBot.create(:directory)
  end

  test 'should geocode an address' do
    address = @directory.create_address!(label: 'Paris')

    GeocodeJob.perform_now(address)

    assert_equal ['Paris', 'fr', 48.8566, 2.3522],
                 address.reload.values_at(:city, :country_code, :latitude, :longitude)
  end

  test 'should locate a city with its outline' do
    city = @directory.delivery_zones.create!(mode: :city, value: 'Paris')

    GeocodeJob.perform_now(city)

    assert_equal %w[FR-75 FR-IDF FR EU],
                 city.reload.values_at(:department_code, :region_code, :country_code, :continent_code)
    assert_equal 'Polygon', city.outline['type']
  end

  test 'should not geocode a country' do
    country = @directory.delivery_zones.create!(mode: :country, value: 'JP')

    stub_method(Geocoder, :search, ->(*) { flunk 'The country must not be geocoded' }) do
      GeocodeJob.perform_now(country)
    end

    assert_equal %w[JP AS], country.reload.values_at(:country_code, :continent_code)
  end

  test 'should keep an unknown place as it was given' do
    unknown = @directory.delivery_zones.create!(mode: :city, value: 'Atlantis')

    GeocodeJob.perform_now(unknown)

    assert_equal 'Atlantis', unknown.reload.value
    assert_nil unknown.country_code
    assert_nil unknown.outline
  end

  test 'should try again later when Nominatim fails' do
    address = @directory.create_address!(label: 'Paris')

    stub_method(Geocoder, :search, ->(*) { raise Geocoder::LookupTimeout }) do
      assert_enqueued_with(job: GeocodeJob, args: [address]) { GeocodeJob.perform_now(address) }
    end

    assert_nil address.reload.city
  end

  test 'should ignore a record deleted in the meantime' do
    address = @directory.create_address!(label: 'Paris')
    address.destroy!

    assert_nothing_raised { perform_enqueued_jobs(only: GeocodeJob) }
  end

  test 'should not enqueue itself again' do
    address = @directory.create_address!(label: 'Paris')

    assert_no_enqueued_jobs(only: GeocodeJob) { GeocodeJob.perform_now(address) }
  end

  test 'should run one at a time, whatever the record' do
    address = @directory.create_address!(label: 'Paris')
    city = @directory.delivery_zones.create!(mode: :city, value: 'Paris')

    assert_equal 1, GeocodeJob.concurrency_limit
    assert_equal GeocodeJob.new(address).concurrency_key, GeocodeJob.new(city).concurrency_key
  end
end
