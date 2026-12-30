class Project < Article
  include Illustrated

  attribute :image, :string

  # Content image embedded in the article body, distinct from the banner
  # shown behind the title.
  def figure
    "projects/#{identifier}/figure.jpg"
  end

  def figure?
    Rails.root.join("app/assets/images/#{figure}").exist?
  end
end
