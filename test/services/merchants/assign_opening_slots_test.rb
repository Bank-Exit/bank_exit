require 'test_helper'

module Merchants
  class AssignOpeningSlotsTest < ActiveSupport::TestCase
    test 'should assign the opening slots of the opening hours saved without callbacks' do
      merchant = FactoryBot.create(:merchant, opening_hours: 'Mo 10:00-12:00')
      merchant.update_columns(opening_hours: 'Mo 10:00-13:00')

      assert_equal 1, AssignOpeningSlots.call
      assert_equal [[600, 780]], merchant.reload.opening_slots
    end

    test 'should remove the opening slots of the removed opening hours' do
      merchant = FactoryBot.create(:merchant, opening_hours: 'Mo 10:00-12:00')
      merchant.update_columns(opening_hours: nil)

      AssignOpeningSlots.call

      assert_nil merchant.reload.opening_slots
    end

    test 'should only update the merchants whose opening slots changed' do
      FactoryBot.create_list(:merchant, 2, opening_hours: 'Mo 10:00-12:00')
      FactoryBot.create(:merchant, opening_hours: nil)

      assert_equal 0, AssignOpeningSlots.call
    end

    test 'should keep the update date of the merchants' do
      merchant = FactoryBot.create(:merchant, opening_hours: 'Mo 10:00-12:00', updated_at: 1.day.ago)
      merchant.update_columns(opening_hours: 'Mo 10:00-13:00')

      assert_no_changes -> { merchant.reload.updated_at } do
        AssignOpeningSlots.call
      end
    end
  end
end
