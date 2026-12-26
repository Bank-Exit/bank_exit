module Admin
  class CommentPolicy < ApplicationPolicy
    pre_check :require_comments_enabled!

    def index?
      admins_or_moderator?
    end

    def update?
      admins_or_moderator? && record.flagged?
    end

    def destroy?
      admins_or_moderator?
    end
  end
end
