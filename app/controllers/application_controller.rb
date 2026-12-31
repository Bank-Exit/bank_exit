class ApplicationController < ActionController::Base
  include HttpAuthConcern if Rails.env.staging?
  include RateLimitable
  include Authentication
  include Impersonation
  prepend ActionPolicy::SimpleDelegator
  include Pagy::Method

  # The session is stored in a cookie of 4 KB at most, which holds several URLs.
  REMEMBERED_URL_MAX_LENGTH = 500

  rate_limit to: 100, within: 1.minute, by: -> { hashed_ip }

  rescue_from ActionPolicy::Unauthorized, with: :unauthorized_access

  helper_method :comments_enabled?, :url_without_blank_params

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def comments_enabled?
    FeatureFlag.enabled?(:comments)
  end

  # The URL without the blank params of its query, nor the blank entries
  # of their arrays (a `coins[]=` submitted by a form without JavaScript).
  def url_without_blank_params(url)
    uri = URI.parse(url)
    query = Rack::Utils.parse_nested_query(uri.query)
    query = query.transform_values { |value| value.is_a?(Array) ? value.compact_blank : value }
    uri.query = query.compact_blank.to_query.presence
    uri.to_s
  end

  # Remembers a URL in session, or forgets the previous one when it is too long:
  # a full cookie raises `ActionDispatch::Cookies::CookieOverflow`.
  def remember_url(session_key, url)
    if url.length <= REMEMBERED_URL_MAX_LENGTH
      session[session_key] = url
    else
      session.delete(session_key)
    end
  end

  def unauthorized_access(exception)
    policy_name = exception.policy.class.to_s.underscore
    message = t("#{policy_name}.#{exception.rule}", scope: 'authorization', default: :default)

    redirect_to main_url_helpers.root_path, alert: message
  end

  # HACK: We must use `Rails.application.routes.url_helpers.root_path` explicitly here
  # because `root_path` or even `main_app.root_path` incorrectly resolve to the
  # engine’s root path when this controller is used in an engine or route-isolated context.
  # Using the full `Rails.application.routes.url_helpers` ensures the redirect goes
  # to the main application's true root path (`/`), avoiding unexpected routing behavior.
  def main_url_helpers
    Rails.application.routes.url_helpers
  end
end
