module Addresses
  class SearchesController < PublicController
    LOOKUPS = %i[nominatim ban_data_gouv_fr].freeze

    before_action :set_lookup

    # @route GET /addresses/search (addresses_search)
    def show
      results = Geocoder.search(params[:q], lookup: @lookup)

      @results = case @lookup
                 when :nominatim
                   results.map(&:display_name) || []
                 when :ban_data_gouv_fr
                   results.first ? results.first.data['features'] : []
                 else
                   []
                 end
    end

    private

    # Only these geocoding services can be queried, so that the endpoint
    # cannot be used as a proxy to any service supported by Geocoder.
    def set_lookup
      @lookup = LOOKUPS.find { |lookup| lookup.to_s == params[:lookup] } || :nominatim
    end
  end
end
