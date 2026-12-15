module Merchants
  # Saves the {Merchant#opening_slots} built from the opening hours, which
  # the synchronization upserts without the callbacks of the model.
  class AssignOpeningSlots < ApplicationService
    BATCH_SIZE = 1_000

    # @return [Integer] number of updated merchants
    def call
      changed_ids_by_slots = Hash.new { |hash, slots| hash[slots] = [] }

      Merchant.pluck(:id, :opening_hours, :opening_slots).each do |id, opening_hours, saved_slots|
        slots = slots_of(opening_hours)

        changed_ids_by_slots[slots] << id if slots != saved_slots
      end

      # `update_all` keeps `updated_at`, which reveals the merchants changed
      # on OpenStreetMap.
      changed_ids_by_slots.each do |slots, ids|
        ids.each_slice(BATCH_SIZE) { Merchant.where(id: it).update_all(opening_slots: slots) }
      end

      changed_ids_by_slots.values.sum(&:size)
    end

    private

    # Many merchants share the same opening hours: each one is converted once.
    def slots_of(opening_hours)
      return if opening_hours.blank?

      @slots_by_opening_hours ||= {}
      @slots_by_opening_hours[opening_hours] ||= OpeningHours::Slots.call(opening_hours)
    end
  end
end
