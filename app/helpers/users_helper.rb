module UsersHelper
  def user_roles_select_helper
    User.roles.keys.map do |role|
      [
        User.human_enum_name(:role, role),
        role
      ]
    end
  end

  def user_status_by_role(role)
    {
      super_admin: 'status-error',
      admin: 'status-warning',
      publisher: 'status-info',
      moderator: 'status-success'
    }[role.to_sym]
  end

  def color_for_role(role)
    {
      super_admin: %w[bg-error text-error-content],
      admin: %w[bg-warning text-warning-content],
      publisher: %w[bg-info text-info-content],
      moderator: %w[bg-success text-success-content]
    }[role.to_sym]
  end
end
