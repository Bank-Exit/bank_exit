module Merchants
  # Detects the time zone of the merchants without one, from their country
  # and coordinates, see {TimeZoneFinder}.
  #
  # An assigned time zone is never detected again: it may have been fixed by
  # an admin. Clearing it in the admin detects it again.
  class AssignTimeZone < ApplicationService
    BATCH_SIZE = 1_000

    # @return [Integer] number of updated merchants
    def call
      ids_by_time_zone = Hash.new { |hash, time_zone| hash[time_zone] = [] }
      merchants = Merchant.where(time_zone: nil).where.not(country: [nil, ''])

      merchants.pluck(:id, :country, :latitude, :longitude).each do |id, country, latitude, longitude|
        time_zone = TimeZoneFinder.call(country, latitude, longitude)

        ids_by_time_zone[time_zone] << id if time_zone
      end

      # `update_all` keeps `updated_at`, which reveals the merchants changed
      # on OpenStreetMap.
      ids_by_time_zone.each do |time_zone, ids|
        ids.each_slice(BATCH_SIZE) { Merchant.where(id: it).update_all(time_zone: time_zone) }
      end

      ids_by_time_zone.values.sum(&:size)
    end
  end
end
