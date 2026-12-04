module TokenAuthenticable
  extend ActiveSupport::Concern
  include ActionController::HttpAuthentication::Token

  # To authenticate a service with a token.
  #
  # Render an :unauthorized if failed.
  def authenticate
    authenticate!
  rescue AuthenticableErrors::UnauthorizedToken => e
    render_unauthorized_authentication(e)
  rescue AuthenticableErrors::ForbiddenToken => e
    render_forbidden_authentication(e)
  end

  # @raise [AuthenticableErrors::Unauthorized] if authentication failed
  # @raise [AuthenticableErrors::UnauthorizedIp] if authentication succeed but IP not allowed
  def authenticate!
    raise AuthenticableErrors::UnauthorizedToken unless current_api_token
    raise AuthenticableErrors::ForbiddenToken unless current_api_token.live?
  end

  # Load and return the current {APIToken} from the `Authorization` header.
  # The token is never read from the URL, which ends up in logs and
  # browser history.
  #
  # @return [APIToken] if token valid
  # @return [nil] otherwise
  def current_api_token
    return @current_api_token if defined?(@current_api_token)

    token = token_and_options(request)&.first
    @current_api_token = token.present? ? APIToken.find_by(token: token) : nil
  end
end
