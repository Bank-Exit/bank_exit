module Addresses
  class SearchesController < PublicController
    LOOKUPS = %i[nominatim ban_data_gouv_fr].freeze

    before_action :set_lookup

    # Nominatim allows about one request per second. Keep a dedicated counter
    # so this proxy does not share the global page-view limit.
    rate_limit to: 1, within: 1.second, only: :show, name: 'nominatim',
               by: -> { hashed_ip },
               if: -> { @lookup == :nominatim }

    # @route GET /addresses/search (addresses_search)
    def show
      results = SafeGeocoder.search(params[:q], lookup: @lookup)

      # Nominatim knows several places by the same name, e.g. a city and its center.
      render json: labels(results).uniq.map { |label| { value: label, text: label } }
    end

    private

    def labels(results)
      case @lookup
      when :nominatim
        results.map(&:display_name)
      when :ban_data_gouv_fr
        features = results.first ? results.first.data['features'] : []
        features.map { |feature| feature['properties']['label'] }
      end
    end

    # Only these geocoding services can be queried, so that the endpoint
    # cannot be used as a proxy to any service supported by Geocoder.
    def set_lookup
      @lookup = LOOKUPS.find { |lookup| lookup.to_s == params[:lookup] } || :nominatim
    end
  end
end
