module Admin
  module Merchants
    # Every back-office role can trigger a manual synchronization,
    # as the refresh button is displayed to all of them.
    class RefreshesPolicy < ApplicationPolicy
      def create?
        true
      end
    end
  end
end
