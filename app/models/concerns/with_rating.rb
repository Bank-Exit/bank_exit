# Average rating of the models with `comments`.
module WithRating
  extend ActiveSupport::Concern

  # Memoized as views read it several times per record. Flagged comments
  # are left out, as in the API.
  #
  # @return [Float, nil] nil when there is no available comment
  def average_rating
    return @average_rating if defined?(@average_rating)

    @average_rating = available_comments.average(:rating)&.to_f
  end
end
