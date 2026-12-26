class ApplicationPolicy < ActionPolicy::Base
  authorize :user, optional: true

  private

  def require_super_admins!
    deny! unless user_role?(:super_admin)
  end

  def require_admins!
    deny! unless user_role?(:super_admin, :admin)
  end

  def require_comments_enabled!
    deny! unless FeatureFlag.enabled?(:comments)
  end

  def admins_or_moderator?
    user_role?(:super_admin, :admin, :moderator)
  end

  def admins_or_publisher?
    user_role?(:super_admin, :admin, :publisher)
  end

  # @param roles [Array<Symbol>] roles of {User}
  # @return [Boolean] false without user
  def user_role?(*roles)
    user.present? && roles.map(&:to_s).include?(user.role)
  end
end
