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
end
