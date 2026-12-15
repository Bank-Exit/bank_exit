module Admin
  class MerchantSyncStepPolicy < ApplicationPolicy
    pre_check :require_super_admins!

    def rerun?
      record.rerunnable?
    end
  end
end
