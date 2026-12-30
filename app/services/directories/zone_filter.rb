module Directories
  class ZoneFilter < DeliveryZonesFilter
    attr_reader :filter_mode, :filter_value, :is_world_filter

    def initialize(relation, **params)
      super(relation)
      extract_filter_from(params.with_indifferent_access)
    end

    def call
      return deliverable_to_zones(DeliveryZone.world) if is_world_filter
      return relation if filter_mode.blank? || filter_value.blank?

      location = searched_location
      return relation.none unless location

      deliverable_to(location.slice(*searched_modes))
    end

    private

    def extract_filter_from(params)
      @is_world_filter = ActiveModel::Type::Boolean.new.cast(params[:world])

      valid_modes = DeliveryZone.modes.keys.map(&:to_sym) - [:world]
      matched_filter = params.slice(*valid_modes).compact_blank.first

      @filter_mode, @filter_value =
        matched_filter ? [matched_filter[0].to_s, matched_filter[1].to_s.strip] : [nil, nil]
    end

    # Searched zone mode and the ones of the larger zones holding it.
    def searched_modes
      COLUMNS_BY_MODE.keys.drop_while { it != filter_mode.to_sym }
    end

    # @return [Hash{Symbol => String, nil}, nil] delivery zone mode => location
    #   value, or nil when the searched zone cannot be geocoded.
    def searched_location
      case filter_mode
      when 'continent'
        continent_code = filter_value.upcase
        { continent: continent_code } if COUNTRY_TO_CONTINENT.value?(continent_code)
      when 'country'
        country_code = filter_value.upcase
        { country: country_code, continent: COUNTRY_TO_CONTINENT[country_code] } if ISO3166::Country[country_code]
      else
        geocoded_location
      end
    end

    def geocoded_location
      result = SafeGeocoder.search(filter_value).first
      return unless result

      country_code = result.country_code&.upcase

      {
        city: result.city || result.town || filter_value,
        department: result.data.dig('address', 'ISO3166-2-lvl6') || filter_value,
        region: result.data.dig('address', 'ISO3166-2-lvl4') || filter_value,
        country: country_code,
        continent: COUNTRY_TO_CONTINENT[country_code]
      }
    end
  end
end
