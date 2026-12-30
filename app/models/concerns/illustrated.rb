# Images of an article stored in `app/assets/images/<collection>/<identifier>/`:
# a 1200×630 banner and a square logo, each with its `-dark` variant.
module Illustrated
  extend ActiveSupport::Concern

  # Square logo of the article.
  def logo
    square = image_path_for('logo.jpg')

    image?(square) ? square : image_path_for('logo.png')
  end

  # Banner shown behind the title of the article and shared on the social
  # networks.
  def banner
    image_path_for('banner.jpg')
  end

  def banner?
    image?(banner)
  end

  def share_image
    banner? ? banner : logo
  end

  private

  def image_path_for(name)
    "#{model_name.collection}/#{identifier}/#{name}"
  end

  def image?(path)
    Rails.root.join('app/assets/images', path).exist?
  end
end
