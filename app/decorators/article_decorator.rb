class ArticleDecorator < ApplicationDecorator
  def title
    Typography.bind_punctuation(object.title)
  end

  def short_title
    Typography.bind_punctuation(object.short_title)
  end

  def overview
    Typography.bind_punctuation(object.overview)
  end

  def missing_content_for_locale?
    missing_content_for_locale == true
  end

  def level?
    level.present?
  end

  def time?
    time.present?
  end

  def created_at?
    created_at.present?
  end
end
