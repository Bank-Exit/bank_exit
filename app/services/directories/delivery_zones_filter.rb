module Directories
  # Base class of the filters keeping the directories that deliver to a
  # location, from its city up to the whole world.
  class DeliveryZonesFilter < ApplicationService
    # Delivery zone mode => column holding its location, from the smallest zone.
    COLUMNS_BY_MODE = {
      city: :city_name,
      department: :department_code,
      region: :region_code,
      country: :country_code,
      continent: :continent_code
    }.freeze

    attr_reader :relation

    def initialize(relation)
      @relation = relation
    end

    private

    # @param location [Hash{Symbol => String, nil}] delivery zone mode => location value.
    # @return [ActiveRecord::Relation] directories delivering to one of the
    #   location zones or to the world.
    def deliverable_to(location)
      zones = location.compact_blank.reduce(DeliveryZone.world) do |matching_zones, (mode, value)|
        matching_zones.or(DeliveryZone.where(mode:, COLUMNS_BY_MODE.fetch(mode) => value))
      end

      deliverable_to_zones(zones)
    end

    # @param zones [ActiveRecord::Relation<DeliveryZone>]
    def deliverable_to_zones(zones)
      relation.includes(:delivery_zones)
              .joins(:delivery_zones)
              .where(delivery_zones: { enabled: true })
              .merge(zones)
    end
  end
end
