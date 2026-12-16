# Atom feed of the index of an `Article` subclass (blogs and tutorials),
# rendered by the shared `articles/index.atom.builder`.
module ArticleFeedable
  extend ActiveSupport::Concern

  class_methods do
    private

    # Templates looked up in `articles/` too, after the ones of the controller.
    def local_prefixes
      [controller_path, 'articles']
    end
  end

  private

  # Articles translated in the current locale, the most recent first: the
  # others would repeat the ones of the default locale.
  #
  # @param articles [Array<ArticleDecorator>]
  # @return [Array<ArticleDecorator>]
  def feed_articles(articles)
    translated_articles = articles.reject(&:missing_content_for_locale?)

    translated_articles.sort_by(&:created_at).reverse
  end
end
