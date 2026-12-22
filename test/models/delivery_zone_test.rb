require 'test_helper'

class DeliveryZoneTest < ActiveSupport::TestCase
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

  test 'should store the outline of a place when it is created' do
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

    delivery_zone.update!(mode: :country, value: 'FR')

    assert_nil delivery_zone.reload.outline
  end

  test 'should not search the outline again when the place is the same' do
    delivery_zone = FactoryBot.create(:delivery_zone, mode: :city, value: 'Paris')

    calls = count_calls(DeliveryZones::FetchOutline, :call) { delivery_zone.update!(enabled: false) }

    assert_equal 0, calls
  end
end
