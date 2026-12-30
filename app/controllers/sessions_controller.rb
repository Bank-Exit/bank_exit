class SessionsController < PublicController
  before_action :require_authentication, only: :destroy
  skip_after_action :record_page_view

  # Named, not to share the counter of the global limit, see {SpamTrap}.
  rate_limit to: 10, within: 3.minutes, only: :create, name: 'logins',
             with: -> { redirect_to new_session_path, alert: t('sessions.create.rate_limited') },
             by: -> { hashed_ip }

  # @route GET /fr/session/new {locale: "fr"} (new_session_fr)
  # @route GET /es/session/new {locale: "es"} (new_session_es)
  # @route GET /de/session/new {locale: "de"} (new_session_de)
  # @route GET /it/session/new {locale: "it"} (new_session_it)
  # @route GET /en/session/new {locale: "en"} (new_session_en)
  # @route GET /session/new
  def new
    redirect_to admin_root_path if authenticated?
  end

  # @route POST /fr/session {locale: "fr"} (session_fr)
  # @route POST /es/session {locale: "es"} (session_es)
  # @route POST /de/session {locale: "de"} (session_de)
  # @route POST /it/session {locale: "it"} (session_it)
  # @route POST /en/session {locale: "en"} (session_en)
  # @route POST /session
  def create
    user = User.authenticate_by(session_params)

    if user&.enabled?
      # An impersonation left by the previous user must not carry over.
      stop_impersonating_user
      start_new_session_for user
      redirect_to after_authentication_url
    else
      redirect_to new_session_path, alert: t('.alert')
    end
  rescue ArgumentError, ActionController::ParameterMissing
    redirect_to new_session_path, alert: t('.alert')
  end

  # @route DELETE /fr/session {locale: "fr"} (session_fr)
  # @route DELETE /es/session {locale: "es"} (session_es)
  # @route DELETE /de/session {locale: "de"} (session_de)
  # @route DELETE /it/session {locale: "it"} (session_it)
  # @route DELETE /en/session {locale: "en"} (session_en)
  # @route DELETE /session
  def destroy
    stop_impersonating_user
    terminate_session
    redirect_to new_session_path, status: :see_other
  end

  private

  def session_params
    params.expect(session: %i[email_address password])
  end
end
