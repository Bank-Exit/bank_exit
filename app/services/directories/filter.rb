module Directories
  class Filter < ApplicationService
    # About 100 m: enough to find the city, without sending the exact position
    # to Nominatim.
    POSITION_DECIMALS = 3

    attr_reader :initial_scope, :params

    def initialize(initial_scope = nil, **params)
      @initial_scope = initial_scope
      @params = params.with_indifferent_access
    end

    def call
      directories = relation.order(position: :asc)
                            .with_attached_logo
                            .eager_load(:string_translations, :text_translations)

      directories = Directories::AroundMeFilter.call(directories, my_location) if around_me? && my_location.present?

      directories = directories.mobility_search(query) if query.present?
      directories = directories.by_category(category) if category.present?
      directories = directories.by_coins(coins) if coins.present?

      Directories::ZoneFilter.call(directories, **params.except(:latitude, :longitude))
    end

    # Around the position given by the browser: without it, as when the page
    # is reloaded, the browser has to locate the visitor again.
    def around_me?
      params[:around_me] == '1' && my_position.present?
    end

    # @return [Geocoder::Result::Base, nil] location of the position, nil when
    #   Nominatim does not find it.
    def my_location
      return @my_location if defined?(@my_location)

      @my_location = SafeGeocoder.search(my_position).first
    end

    private

    def relation
      @relation ||= initial_scope || Directory.enabled
    end

    # Rounded here too: the position comes from the visitor, who can send
    # an exact one.
    #
    # @return [Array(Float, Float), nil] latitude and longitude, nil when
    #   missing or out of the globe
    def my_position
      latitude = coordinate(params[:latitude], max: 90)
      longitude = coordinate(params[:longitude], max: 180)

      [latitude, longitude] if latitude && longitude
    end

    # @return [Float, nil] nil when not a number between -max and max
    def coordinate(value, max:)
      number = Float(value, exception: false)
      return unless number&.between?(-max, max)

      number.round(POSITION_DECIMALS)
    end

    def query
      params[:query]
    end

    def category
      params[:category]
    end

    def coins
      params[:coins]
    end
  end
end
