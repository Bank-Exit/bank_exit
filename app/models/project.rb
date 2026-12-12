class Project < Article
  include Illustrated

  attribute :image, :string

  def cover?
    Rails.root.join("app/assets/images/#{cover}").exist?
  end

  def cover
    "projects/#{identifier}/cover.jpg"
  end

  # The cover replaces the banner of a project which has none yet.
  def share_image
    illustration? ? illustration : cover
  end

  private

  def crypto_box?
    identifier == 'sticker'
  end

  def libre_monero?
    identifier == 'libremonero'
  end
end
