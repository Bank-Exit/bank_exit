module ArticlesHelper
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
end
