module Merchants
  class ItinerariesController < PublicController
    # Each itinerary queries Nominatim for the start address, then OSRM.
    # Named, not to share the counter of the global limit, see {SpamTrap}.
    rate_limit to: 10, within: 1.minute, only: :create, name: 'itineraries', by: -> { hashed_ip }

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
      return redirect_to_navigation_app(start) if navigation_app

      @no_results = start.nil?
      return if @no_results

      @my_lat, @my_lon = start
      @use_my_position = use_my_position?
      @detailed_steps = detailed_steps?
      compute_routing
    end

    private

    def set_merchant
      @merchant = Merchant.available.find_by_param!(params.expect(:merchant_id)).decorate
    end

    def itinerary_params
      @itinerary_params ||= params.expect(
        itinerary: %i[my_address use_my_position latitude longitude detailed_steps app]
      )
    end

    # @return [Array<Float>, nil] latitude and longitude of the start
    def start_coordinates
      return my_position if use_my_position?

      SafeGeocoder.search(itinerary_params[:my_address]).first&.coordinates
    end

    # Given by the geolocation of the browser.
    #
    # @return [Array<Float>, nil]
    def my_position
      latitude = Float(itinerary_params[:latitude], exception: false)
      longitude = Float(itinerary_params[:longitude], exception: false)

      [latitude, longitude] if latitude && longitude
    end

    def compute_routing
      @routing = OSRMRouterAPI.new.calculate_itinerary(
        @my_lat, @my_lon, @merchant.latitude, @merchant.longitude,
        detailed_steps: @detailed_steps
      )

      if @routing.success? && @routing['code'] == 'Ok'
        @route = @routing['routes'].first
        @start_address = @routing['waypoints'].first['name']
      else
        @no_results = true
      end
    rescue OSRMRouterAPI::Error => e
      Rails.logger.error { "[#{self.class}] #{e.message}" }
      @no_results = true
    end

    # @param start [Array<Float>, nil] latitude and longitude of the start
    def redirect_to_navigation_app(start)
      if start.nil?
        redirect_to new_merchant_itinerary_path(@merchant), alert: t('merchants.itineraries.details.no_results')
        return
      end

      url = NavigationApp.itinerary_url(navigation_app, start, [@merchant.latitude, @merchant.longitude])
      redirect_to url, allow_other_host: true
    end

    # @return [String, nil] a key of {NavigationApp::NAMES}, or `nil` for the itinerary of the site
    def navigation_app
      itinerary_params[:app].presence_in(NavigationApp::NAMES.keys)
    end

    def use_my_position?
      itinerary_params[:use_my_position] == '1'
    end

    def detailed_steps?
      itinerary_params[:detailed_steps] == '1'
    end
  end
end
