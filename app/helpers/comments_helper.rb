module CommentsHelper
  # Options of the rating select, from the best rating to the worst.
  #
  # @return [Array<Array(String, Integer)>] e.g. `["⭐⭐ (2/5)", 2]`
  def comment_rating_select_input
    best_rating = Comment::RATINGS.max

    Comment::RATINGS.reverse_each.map do |rating|
      stars = '⭐' * rating
      label = "#{stars} (#{rating}/#{best_rating})"

      [label, rating]
    end
  end

  # The directories have no page of their own in the admin: their form is
  # opened instead, or their public page without the right to edit them.
  #
  # @param commentable [Merchant, Directory]
  def admin_commentable_path(commentable)
    return admin_merchant_path(commentable) if commentable.is_a?(Merchant)

    if allowed_to?(:edit?, commentable, with: Admin::DirectoryPolicy)
      edit_admin_directory_path(commentable)
    else
      directory_path(commentable)
    end
  end
end
