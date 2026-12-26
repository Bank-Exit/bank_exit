class CommentPolicy < ApplicationPolicy
  pre_check :require_comments_enabled!

  def index?
    true
  end

  def new?
    create?
  end

  def create?
    true
  end

  def report?
    !record.flagged?
  end
end
