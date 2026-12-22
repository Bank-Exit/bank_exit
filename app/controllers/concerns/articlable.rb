# Index and show pages of an `Article` subclass (blogs, projects and
# tutorials), whose routes and header translation are named after the
# controller.
module Articlable
  extend ActiveSupport::Concern

  included do
    add_breadcrumb proc { I18n.t('application.header.home') }, :root_path
    add_breadcrumb proc { I18n.t("application.header.#{controller_name}") }, :"#{controller_name}_path"
  end

  private

  # Adds the breadcrumb and meta tags of the shown article, and sets the
  # previous and next articles of its navigation.
  #
  # @param article [ArticleDecorator]
  def prepare_article_page(article)
    add_breadcrumb article.title, polymorphic_path(article)

    set_meta_tags title: article.title,
                  description: article.overview,
                  og: { type: 'article' }

    add_article_image(article) if article.share_image?
    add_article_urls(article)

    @previous_article, @next_article = article.object.class.neighbors(article).map { it&.decorate }
  end

  # Large card for a wide illustration, small one for a square logo.
  def add_article_image(article)
    card = article.illustration? ? 'summary_large_image' : 'summary'

    set_meta_tags helpers.share_image_tags(helpers.image_url(article.share_image), card: card)
  end

  # An article which is not translated displays the content of the default
  # locale: only the URLs of its translations must be indexed.
  def add_article_urls(article)
    urls = helpers.alternate_urls do |locale|
      polymorphic_url(article, locale: locale) if locale.to_sym.in?(article.translated_locales)
    end
    canonical = urls[I18n.locale] || urls[I18n.default_locale]

    set_meta_tags canonical: canonical,
                  alternate: urls,
                  og: { url: canonical },
                  twitter: { url: canonical }
  end
end
