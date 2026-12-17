module Merchants
  class ItinerariesController < PublicController
    # Each itinerary queries Nominatim for the start address, then OSRM.
    rate_limit to: 10, within: 1.minute, only: :create, by: -> { hashed_ip }

    before_action :set_merchant

    # @route GET /fr/merchants/:merchant_id/itinerary/new {locale: "fr"} (new_merchant_itinerary_fr)
    # @route GET /es/merchants/:merchant_id/itinerary/new {locale: "es"} (new_merchant_itinerary_es)
    # @route GET /de/merchants/:merchant_id/itinerary/new {locale: "de"} (new_merchant_itinerary_de)
    # @route GET /it/merchants/:merchant_id/itinerary/new {locale: "it"} (new_merchant_itinerary_it)
    # @route GET /en/merchants/:merchant_id/itinerary/new {locale: "en"} (new_merchant_itinerary_en)
    # @route GET /merchants/:merchant_id/itinerary/new
    def new; end

    # @route POST /fr/merchants/:merchant_id/itinerary {locale: "fr"} (merchant_itinerary_fr)
    # @route POST /es/merchants/:merchant_id/itinerary {locale: "es"} (merchant_itinerary_es)
    # @route POST /de/merchants/:merchant_id/itinerary {locale: "de"} (merchant_itinerary_de)
    # @route POST /it/merchants/:merchant_id/itinerary {locale: "it"} (merchant_itinerary_it)
    # @route POST /en/merchants/:merchant_id/itinerary {locale: "en"} (merchant_itinerary_en)
    # @route POST /merchants/:merchant_id/itinerary
    def create
      start = start_coordinates

      @no_results = start.nil?
      return if @no_results

      @my_lat, @my_lon = start

      @routing = OSRMRouterAPI.new.calculate_itinerary(
        @my_lat, @my_lon, @merchant.latitude, @merchant.longitude,
        detailed_steps: detailed_steps?
      )

      if @routing.success?
        @route = @routing['routes'].first
        @start_address = @routing['waypoints'].first['name']
      else
        @no_results = true
      end
    end

    private

    def set_merchant
      @merchant = Merchant.find_by_param!(params.expect(:merchant_id)).decorate
    end

    # @return [Array<Float>, nil] latitude and longitude of the start
    def start_coordinates
      return my_position if use_my_position?

      Geocoder.search(params.dig(:itinerary, :my_address)).first&.coordinates
    end

    # Given by the geolocation of the browser.
    #
    # @return [Array<Float>, nil]
    def my_position
      latitude = Float(params.dig(:itinerary, :latitude), exception: false)
      longitude = Float(params.dig(:itinerary, :longitude), exception: false)

      [latitude, longitude] if latitude && longitude
    end

    def use_my_position?
      params.dig(:itinerary, :use_my_position) == '1'
    end

    def detailed_steps?
      @detailed_steps = params.dig(:itinerary, :detailed_steps) == '1'
    end
  end
end
