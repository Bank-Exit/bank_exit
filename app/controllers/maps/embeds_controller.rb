module Maps
  class EmbedsController < ApplicationController
    allow_unauthenticated_access

    content_security_policy do |policy|
      policy.frame_ancestors '*'
    end

    include Localizable
    include Analyticable

    before_action :set_options
    after_action :remove_frame_header

    layout 'minimal'

    # @route GET /fr/map/embed {locale: "fr"} (maps_embed_fr)
    # @route GET /es/map/embed {locale: "es"} (maps_embed_es)
    # @route GET /de/map/embed {locale: "de"} (maps_embed_de)
    # @route GET /it/map/embed {locale: "it"} (maps_embed_it)
    # @route GET /en/map/embed {locale: "en"} (maps_embed_en)
    # @route GET /map/embed (map_embed)
    def show; end

    private

    # The options missing from the URL are the ones of the {Setting}.
    def set_options
      setting = Setting.current

      @theme = Setting::EMBED_THEMES[params[:theme].presence || setting.embed_theme]

      @latitude = params[:latitude].presence || setting.map_latitude
      @longitude = params[:longitude].presence || setting.map_longitude
      @zoom = params[:zoom].presence || setting.map_zoom

      @gesture_handling = params[:gestureHandling].presence || setting.embed_gesture_handling
      @fit_bounds = params[:fitBounds].presence || setting.embed_fit_bounds
      @use_clusters = params[:clusters].presence || setting.embed_clusters
      @show_attribution = params[:attribution].presence || setting.embed_attribution

      @default_filters = default_filters(setting)
    end

    # The country and the continent go together: the default continent would
    # hide the merchants of a country chosen elsewhere.
    #
    # @return [Hash] filters of the merchants to add to the ones of the URL
    def default_filters(setting)
      filters = {}

      if params[:country].blank? && params[:continent].blank?
        filters[:country] = setting.embed_country
        filters[:continent] = setting.embed_continent
      end

      filters[:coins] = setting.embed_coins if params[:coins].blank?

      filters.compact_blank
    end

    # Remove default Rails header to allow map embedding
    # @see https://guides.rubyonrails.org/security.html#configuring-the-default-headers
    def remove_frame_header
      response.header.delete('X-Frame-Options')
    end
  end
end
