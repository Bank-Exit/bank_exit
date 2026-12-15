require 'test_helper'

module Merchants
  class AssignTimeZoneTest < ActiveSupport::TestCase
    test 'should assign the time zone of the merchants saved without callbacks' do
      merchant = FactoryBot.create(:merchant)
      merchant.update_columns(country: 'ES', latitude: 28.12, longitude: -15.43, time_zone: nil)

      assert_equal 1, AssignTimeZone.call
      assert_equal 'Atlantic/Canary', merchant.reload.time_zone
    end

    test 'should keep the time zone fixed by an admin' do
      merchant = FactoryBot.create(:merchant, country: 'ES', latitude: 28.12, longitude: -15.43,
                                              time_zone: 'Europe/Madrid')

      assert_equal 0, AssignTimeZone.call
      assert_equal 'Europe/Madrid', merchant.reload.time_zone
    end

    test 'should not assign a time zone to the merchants without country' do
      merchant = FactoryBot.create(:merchant, country: nil)

      assert_equal 0, AssignTimeZone.call
      assert_nil merchant.reload.time_zone
    end

    test 'should keep the update date of the merchants' do
      merchant = FactoryBot.create(:merchant, updated_at: 1.day.ago)
      merchant.update_columns(time_zone: nil)

      assert_no_changes -> { merchant.reload.updated_at } do
        assert_equal 1, AssignTimeZone.call
      end
    end
  end
end
