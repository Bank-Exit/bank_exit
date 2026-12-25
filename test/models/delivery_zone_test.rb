require 'test_helper'

class DeliveryZoneTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  test 'should define its modes as an enum' do
    assert_matches define_enum_for(:mode).with_values(%w[city department region country continent world]),
                   DeliveryZone.new
  end

  test 'should require a value when the zone is not the world' do
    assert_matches validate_presence_of(:value), FactoryBot.build(:delivery_zone, mode: :country)
  end

  test 'should not require a value when the zone is the world' do
    assert_not_matches validate_presence_of(:value), FactoryBot.build(:delivery_zone, mode: :world)
  end

  test 'should be located in the background when it is created' do
    directory = FactoryBot.create(:directory)

    stub_method(Geocoder, :search, ->(*) { flunk 'The zone must be located in the background' }) do
      assert_enqueued_jobs(1, only: GeocodeJob) { directory.delivery_zones.create!(mode: :city, value: 'Paris') }
    end
  end

  test 'should store the outline of a located place' do
    delivery_zone = FactoryBot.create(:delivery_zone, mode: :city, value: 'Paris')

    assert_equal 'Polygon', delivery_zone.reload.outline['type']
  end

  test 'should save a place without outline' do
    delivery_zone = FactoryBot.create(:delivery_zone, mode: :city, value: 'Atlantis')

    assert_predicate delivery_zone, :persisted?
    assert_nil delivery_zone.outline
  end

  test 'should remove the outline of a place replaced by a country' do
    delivery_zone = FactoryBot.create(:delivery_zone, mode: :city, value: 'Paris')

    perform_enqueued_jobs(only: GeocodeJob) { delivery_zone.update!(mode: :country, value: 'FR') }

    assert_nil delivery_zone.reload.outline
  end

  test 'should not be located again when the place is the same' do
    delivery_zone = FactoryBot.create(:delivery_zone, mode: :city, value: 'Paris')

    assert_no_enqueued_jobs(only: GeocodeJob) { delivery_zone.update!(enabled: false) }
  end
end
