module Admin
  class UserPolicy < ApplicationPolicy
    # Users can update themselves through `Admin::ProfilesController`
    # which does not permit `role` and `enabled`.
    pre_check :require_super_admins!

    def index?
      true
    end

    def new?
      create?
    end

    def create?
      true
    end

    def edit?
      update?
    end

    def update?
      true
    end

    def destroy?
      true
    end

    def impersonate?
      user.id != record.id
    end

    def analytics?
      FeatureFlag.enabled?(:analytics)
    end

    def mission_control?
      true
    end

    def monitor?
      FeatureFlag.enabled?(:monitor)
    end
  end
end
