# Lets a user browse the application as another user: `current_user` is the
# impersonated user, `true_user` the logged in one.
#
# Inspired by the `pretender` gem (MIT License, copyright (c) 2013 Andrew
# Kane).
module Impersonation
  extend ActiveSupport::Concern

  SESSION_KEY = :impersonated_user_id

  included do
    helper_method :true_user
  end

  private

  def current_user
    impersonated_user || true_user
  end

  def true_user
    Current.user
  end

  def impersonate_user(user)
    @impersonated_user = user
    session[SESSION_KEY] = user.id
  end

  def stop_impersonating_user
    @impersonated_user = nil
    session.delete(SESSION_KEY)
  end

  def impersonated_user
    return @impersonated_user if @impersonated_user
    return unless session[SESSION_KEY]

    # The session of the logged in user expired during the impersonation.
    unless true_user
      stop_impersonating_user
      return
    end

    @impersonated_user = User.find_by(id: session[SESSION_KEY])
  end
end
