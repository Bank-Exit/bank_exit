module ArticlesHelper
  ARTICLE_TYPE_BADGE_CLASSES = {
    'project' => 'badge-primary',
    'blog' => 'badge-info',
    'tutorial' => 'badge-success'
  }.freeze

  # Link to another article, written with its title in the current locale so
  # that the content referencing it follows its renaming. An unknown identifier
  # raises an error instead of rendering a broken link.
  #
  # @param article_class [Class<Article>] `Blog` or `Tutorial`
  # @param identifier [String]
  def article_link_to(article_class, identifier)
    article = article_class.find(identifier)

    link_to article.title, polymorphic_path(article)
  end

  # @param article [Article]
  # @return [String] color of the badge showing the type of the article
  def article_type_badge_class(article)
    ARTICLE_TYPE_BADGE_CLASSES.fetch(article.model_name.singular)
  end
end
