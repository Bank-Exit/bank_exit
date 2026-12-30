module Admin
  class UserPolicy < ApplicationPolicy
    MAIN_ADMINISTRATOR_ID = 1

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
      user.id != record.id && record.id != MAIN_ADMINISTRATOR_ID
    end

    def impersonate?
      user.id != record.id && record.enabled?
    end

    # Only the main administrator receives the test emails.
    def send_test_email?
      record.id == MAIN_ADMINISTRATOR_ID
    end

    def analytics?
      FeatureFlag.enabled?(:analytics)
    end

    def mission_control?
      true
    end
  end
end
