module Maps
  class ReferersController < PublicController
    skip_after_action :record_page_view

    # @route PATCH /maps/referer (maps_referer)
    # @route PUT /maps/referer (maps_referer)
    def update
      url = params[:map_referer_url]
      remember_url(:map_referer_url, url) if website_url?(url)

      head :ok
    end

    private

    # Only the URLs of this website are kept, since the value is used as the
    # `href` of the breadcrumb (e.g. no `javascript:` or external URL).
    def website_url?(url)
      uri = URI.parse(url.to_s)
      uri.is_a?(URI::HTTP) && uri.host == request.host
    rescue URI::InvalidURIError
      false
    end
  end
end
