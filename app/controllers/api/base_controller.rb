module API
  class BaseController < ActionController::API
    include RateLimitable
    include Localizable
    include TokenAuthenticable
    include Renderer
    include APIResponder

    MAX_PER_PAGE = 100

    rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

    rate_limit to: 100, within: 1.minute, name: 'api_v1',
               by: -> { api_rate_limit_key }, with: :render_rate_limited

    before_action :authenticate
    after_action :increment_requests_count

    private

    def api_rate_limit_key
      token = current_api_token
      return "ip:#{hashed_ip}" unless token&.live?

      "token:#{token.id}"
    end

    def increment_requests_count
      @current_api_token.increment!(:requests_count)
    end

    def should_redirect_to_localized_path?
      false
    end

    def per_page
      return Pagy::OPTIONS[:limit] unless per.positive?

      [per, MAX_PER_PAGE].min
    end

    def with_comments?
      params[:with_comments] == 'true'
    end
  end
end
