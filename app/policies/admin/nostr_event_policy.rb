module Admin
  class NostrEventPolicy < ApplicationPolicy
    pre_check :require_super_admins!

    def index?
      FeatureFlag.enabled?(:nostr)
    end

    def show?
      index?
    end
  end
end
