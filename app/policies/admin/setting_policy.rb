module Admin
  class SettingPolicy < ApplicationPolicy
    pre_check :require_super_admins!

    def edit?
      update?
    end

    def update?
      true
    end
  end
end
