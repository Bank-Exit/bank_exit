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
end
